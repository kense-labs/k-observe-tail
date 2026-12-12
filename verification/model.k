import std;
import observe_tail from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var n = 0;
    for length in 5 { for count in 6 { for cap in 12 { for tail in 2 {
        let record = str("abcd"[0..length], "\n"); var data = str(""); for j in count { data.append(record); } if tail == 1 { data.append("unterminated"); }
        var c = observe_tail::Cursor { .. }; var out = str("x"); let rc = observe_tail::consume(data, cap + 1, c, out);
        let possible = cap / (length + 1); let fit = if possible < count { possible } else { count };
        let ok = count == 0 || fit > 0; let expected = fit * (length + 1);
        law(n, ok, rc == 0, c.records == fit && c.offset == expected && out[1..] == data[0..expected]); n += 1;
    } } } }
}
