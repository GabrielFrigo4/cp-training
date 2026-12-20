use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).expect("failed to read stdin");
    let mut iter = input.split_whitespace();
    if let Some(first) = iter.next() {
        println!("{}", first);
    }
}
