namespace observe_tail;
import std;
import .internal.tail_crc;
import os;
struct Cursor { generation: i64 = 0, offset: i64 = 0, crc: u32 = 0, records: i64 = 0 }
inline fn tail_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid cursor or budget"; } if rc == 2 { return "next line does not fit"; } if rc == 3 { return "file absent or unreadable"; } if rc == 4 { return "prefix changed or truncated"; } if rc == 5 { return "backup no longer retained"; } return "partial line in closed generation";
}
// Only emit entire LF-terminated records. A full buffer leaves the next record pending.
fn consume(bytes: const u8[:], limit: i64, c: Cursor&, out: u8[>..]&) -> i64 {
    if c.offset < 0 || c.records < 0 || limit < 0 || out.len > limit { return 1; }
    if c.offset > bytes.len || tail_crc::checksum(bytes[0..c.offset]) != c.crc { return 4; }
    var stop = c.offset; var count = 0;
    for i in c.offset..bytes.len {
        if bytes[i] == 10 {
            if i + 1 - c.offset > limit - out.len { if count == 0 { return 2; } break; }
            stop = i + 1; count += 1;
        }
    }
    if count > 9223372036854775807 - c.records { return 1; }
    let part = bytes[c.offset..stop]; let next = tail_crc::update(c.crc, part);
    out.append(part); c.crc = next; c.offset = stop; c.records += count; return 0;
}
inline fn snapshot(path: const u8[:], buf: u8[>..]&) -> bool {
    if stat_kind(path, false) != 1 { return false; }
    let fd = os_reader::open(path); if fd == 0 { return false; } defer os_reader::close(fd);
    loop { let n = os_reader::read(fd, buf, 65536); if n < 0 || buf.len > 67108864 { return false; } if n == 0 { return true; } }
}
// Take a stable view between rotations. Each call reads at most one generation.
inline fn follow_file(path: const u8[:], current: i64, backups: i64, limit: i64, c: Cursor&, out: u8[>..]&) -> i64 {
    if path.len == 0 || contains(path, 0) || c.generation < 0 || current < c.generation || backups < 0 || backups > 32 { return 1; }
    let age = current - c.generation; if age > backups { return 5; }
    let file = if age == 0 { str(path) } else { str(path, ".", age) };
    var data = str(""); if !snapshot(file, data) { return 3; }
    if age > 0 && data.len > 0 && data[data.len - 1] != 10 { return 6; }
    let rc = consume(data, limit, c, out); if rc != 0 { return rc; }
    if age > 0 && c.offset == data.len { c.generation += 1; c.offset = 0; c.crc = 0; }
    return 0;
}
