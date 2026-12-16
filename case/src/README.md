> **RetroBay Play:** this is a copy of [ShimonBox](https://github.com/ubitux/shimonbox) (commit c644a59) used to generate the RetroBay Play case. Our changes are in `case.scad` and `cases/bbb.scad`, marked "RetroBay Play". The pictures, preview GIFs and Makefiles are not copied here: the links below load the pictures from the upstream repository, and `../build.sh` builds the RetroBay Play parts (the `make` instructions below are for the upstream repository).

ShimonBox
=========

ShimonBox is an [OpenSCAD][openscad] project aiming at providing
semi-automatically generated 3D printable cases for development boards.

See [pkh.me introduction blog post][blog-post] for more information.

[openscad]: http://www.openscad.org
[blog-post]: http://blog.pkh.me/p/24-making-development-board-cases-with-shimonbox.html


Supported boards
----------------

| Board name                                   | Preview                                          |
| -------------------------------------------- | ------------------------------------------------ |
| [BeagleBone Black](boards/bbb.scad)          | ![BeagleBone Black](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/boards/gif/bbb.gif)          |
| [Cubieboard](boards/cubieboard.scad)         | ![Cubieboard](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/boards/gif/cubieboard.gif)         |
| [Hikey (LeMaker)](boards/hikey.scad)         | ![Hikey](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/boards/gif/hikey.gif)                   |
| [NanoPi Neo 2](boards/nanopi_neo2.scad)      | ![NanoPi Neo 2](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/boards/gif/nanopi_neo2.gif)      |
| [Orange Pi Zero](boards/orangepi_zero.scad)  | ![Orange Pi Zero](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/boards/gif/orangepi_zero.gif)  |
| [Raspberry Pi 3](boards/rpi3.scad)           | ![Raspberry Pi 3](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/boards/gif/rpi3.gif)           |


Corresponding cases
-------------------

| Board name                                   | Preview                                          | Status                                                                                   |
| -------------------------------------------- | ------------------------------------------------ | ---------------------------------------------------------------------------------------- |
| [BeagleBone Black](cases/bbb.scad)           | ![BeagleBone Black](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/cases/gif/bbb.gif)           | [VERIFIED](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/bbb.jpg):<br />![BeagleBone Black](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/small/bbb.jpg)                   |
| [Cubieboard](cases/cubieboard.scad)          | ![Cubieboard](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/cases/gif/cubieboard.gif)          | [VERIFIED](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/cubieboard.jpg):<br />![Cubieboard](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/small/cubieboard.jpg)            |
| [Hikey (LeMaker)](cases/hikey.scad)          | ![Hikey](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/cases/gif/hikey.gif)                    | [VERIFIED](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/hikey.jpg):<br />![Hikey](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/small/hikey.jpg)                          |
| [NanoPi Neo 2](cases/nanopi_neo2.scad)       | ![NanoPi Neo 2](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/cases/gif/nanopi_neo2.gif)       | [VERIFIED](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/nanopi_neo2.jpg):<br />![NanoPi Neo 2](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/small/nanopi_neo2.jpg)       |
| [Orange Pi Zero](cases/orangepi_zero.scad)   | ![Orange Pi Zero](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/cases/gif/orangepi_zero.gif)   | [VERIFIED](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/orangepi_zero.jpg):<br />![Orange Pi Zero](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/small/orangepi_zero.jpg) |
| [Raspberry Pi 3](cases/rpi3.scad)            | ![Raspberry Pi 3](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/cases/gif/rpi3.gif)            | [VERIFIED](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/rpi3.jpg):<br />![Raspberry Pi 3](https://raw.githubusercontent.com/ubitux/shimonbox/c644a592915707d5ffe802d9e1c7bbe409d99753/pics/small/rpi3.jpg)                   |


Usage
-----

To make all the `.stl` files, run `make`. The resulting files will be found in
the [cases/](cases) directory.

If you're looking at building individual parts, you can use `make
cases/<board>-<part>.stl` where `<board>` is the board name and `<part>` is the
part you want to build (`bottom`, `top`, or `button`).
