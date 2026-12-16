// Copyright (c) 2017 Clément Bœsch <u pkh.me>
//
// Permission to use, copy, modify, and distribute this software for any
// purpose with or without fee is hereby granted, provided that the above
// copyright notice and this permission notice appear in all copies.
//
// THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
// WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
// MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
// ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
// WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
// ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
// OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

use <../boards/bbb.scad>
use <../case.scad>
use <../utils.scad>

board_dim = map_get(beaglebone_black_info(), "board_dim");

cfg = [
    ["min_z", 4],
    ["max_z", 7.5],
    ["vents", default_vents(board_dim)],
    // RetroBay Play: texts engraved on the lid: the name, between a header slot and the vent,
    // and the names of the two buttons at the network-jack end, right above each pin
    // (the board's POWER button is the one next to the network jack, RESET the one at the edge)
    ["labels", [
        ["RetroBay Play", "SN Pro:style=Black", 5.5, [ -1.5,  13.9], 0.6],
        ["POWER",         "SN Pro:style=Black", 2.6, [-35.1, 18.55], 0.6],
        ["RESET",         "SN Pro:style=Black", 2.6, [-35.1, 28.05], 0.6],
    ]],
];

mode = "demo";
case("bbb", cfg, mode);
