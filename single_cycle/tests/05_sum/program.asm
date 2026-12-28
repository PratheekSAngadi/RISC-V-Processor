.text
addi x1, x0, 5
addi x2, x0, 0
LOOP:
beq x1, x0, DONE
add x2, x2, x1
addi x1, x1, -1
beq x0, x0, LOOP
DONE:
sw x2, 0(x0)
beq x0, x0, DONE
