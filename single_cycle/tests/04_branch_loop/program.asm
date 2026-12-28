.text
addi x1, x0, -1
addi x2, x0, 1
beq x1, x2, FAIL
addi x3, x0, 3
LOOP:
addi x3, x3, -1
beq x3, x0, DONE
beq x0, x0, LOOP
DONE:
sw x3, 0(x0)
beq x0, x0, DONE
FAIL:
addi x31, x0, -1
beq x0, x0, FAIL
