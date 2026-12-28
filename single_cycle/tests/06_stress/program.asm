.text
addi x0, x0, 7
addi x1, x0, -1
addi x2, x0, 1
add x3, x1, x2
sub x4, x2, x1
beq x1, x2, FAIL
addi x5, x0, -16
srai x6, x5, 2
srli x7, x5, 2
addi x8, x0, 33
sll x9, x2, x8
slt x10, x1, x2
sltu x11, x1, x2
andi x12, x1, 15
xori x13, x1, -1
or x14, x12, x5
and x15, x12, x6
xor x16, x1, x12
addi x17, x0, 40
sw x5, 36(x0)
lw x18, -4(x17)
sw x15, 4(x0)
sw x12, 8(x0)
lw x19, 4(x0)
addi x20, x0, 3
LOOP:
addi x20, x20, -1
beq x20, x0, DONE
beq x0, x0, LOOP
DONE:
sw x20, 0(x0)
beq x0, x0, DONE
FAIL:
addi x31, x0, -1
beq x0, x0, FAIL
