#-------------------------------------------------------------------------------
# Binary turtle graphics - version 1, variant B (project 4.15)
# Reads 16-bit turtle commands from input.bin and prints them.
# Step 1: print every word in binary, in 4-bit groups.
#-------------------------------------------------------------------------------
	.eqv	SYS_PUTSTR, 4
	.eqv	SYS_PUTCHAR, 11
	.eqv	SYS_CLOSE, 57
	.eqv	SYS_READ, 63
	.eqv	SYS_EXIT, 93
	.eqv	SYS_OPEN, 1024

	.data
fname:	.asciz	"input.bin"
err_open:	.asciz	"Cannot open input.bin\n"
wbuf:	.space	2			# the two bytes of the current word

	.text
# s0 - file descriptor
main:
	la	a0, fname
	li	a1, 0			# read-only
	li	a7, SYS_OPEN
	ecall
	bltz	a0, open_failed		# -1 means the file was not opened
	mv	s0, a0

next_word:
	mv	a0, s0
	jal	read_word
	bltz	a0, finish		# no more words
	jal	print_bits
	li	a0, '\n'
	li	a7, SYS_PUTCHAR
	ecall
	j	next_word

finish:
	mv	a0, s0
	li	a7, SYS_CLOSE
	ecall
	li	a0, 0			# exit code 0 - success
	li	a7, SYS_EXIT
	ecall

open_failed:
	la	a0, err_open
	li	a7, SYS_PUTSTR
	ecall
	li	a0, 1			# exit code 1 - error
	li	a7, SYS_EXIT
	ecall

#-------------------------------------------------------------------------------
# read_word - reads the next 16-bit big-endian word from a file
# arguments:	a0 - file descriptor
# returns:	a0 - the word (0..0xFFFF), or -1 if two bytes could not be read
read_word:
	la	a1, wbuf
	li	a2, 2
	li	a7, SYS_READ
	ecall				# a0 = number of bytes read
	li	t0, 2
	bne	a0, t0, rw_end
	la	t0, wbuf
	lbu	a0, 0(t0)		# first byte in the file = upper half
	lbu	t1, 1(t0)		# second byte = lower half
	slli	a0, a0, 8
	or	a0, a0, t1
	ret
rw_end:
	li	a0, -1
	ret

#-------------------------------------------------------------------------------
# print_bits - prints a 16-bit word in binary, with a space after every 4 bits
# arguments:	a0 - the word
# returns:	none
print_bits:
	mv	t0, a0			# t0 - the word (a0 is needed for ecall)
	li	t1, 15			# t1 - number of the bit being printed
	li	a7, SYS_PUTCHAR
pb_loop:
	srl	a0, t0, t1		# move bit t1 to position 0
	andi	a0, a0, 1		# drop all the other bits
	addi	a0, a0, '0'		# 0/1 -> '0'/'1'
	ecall
	andi	t2, t1, 3		# t2 = t1 mod 4
	bnez	t2, pb_same_group
	li	a0, ' '			# bits 12, 8, 4 and 0 end a group
	ecall
pb_same_group:
	addi	t1, t1, -1
	bgez	t1, pb_loop
	ret
