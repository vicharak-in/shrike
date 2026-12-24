/* SPDX-License-Identifier: GPL-2.0-only */
/* Embeds the file named by BITSTREAM_FILE (set from CMake) into the image. */
    .section .rodata.bitstream, "a"
    .balign 4
    .global bitstream_start
    .global bitstream_end
bitstream_start:
    .incbin BITSTREAM_FILE
bitstream_end:
    .balign 4
