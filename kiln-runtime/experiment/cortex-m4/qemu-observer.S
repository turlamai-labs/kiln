/* Simulator-only observer. Not linked into the hardware runtime. */
.syntax unified
.cpu cortex-m4
.thumb
.section .text.kiln_test,"ax",%progbits
.global kiln_test_initialized
.type kiln_test_initialized,%function
.thumb_func
kiln_test_initialized:
  ldr r0, =kiln_data_probe
  ldr r0, [r0]
  ldr r1, =0x12345678
  cmp r0, r1
  bne fail
  ldr r0, =__bss_start
  ldr r1, =__bss_end
1:
  cmp r0, r1
  bhs 2f
  ldr r2, [r0], #4
  cmp r2, #0
  bne fail
  b 1b
2:
  mrs r0, msp
  ldr r1, =__stack_top
  cmp r0, r1
  bne fail
  bx lr
.global kiln_test_finished
.type kiln_test_finished,%function
.thumb_func
kiln_test_finished:
  ldr r0, =kiln_done
  ldr r0, [r0]
  cmp r0, #1
  bne fail
  ldr r0, =kiln_result
  ldr r0, [r0]
  ldr r1, =KILN_EXPECTED
  cmp r0, r1
  bne fail
  ldr r1, =success_args
  b exit_host
fail:
  ldr r1, =failure_args
exit_host:
  movs r0, #0x20
  bkpt #0xab
3:
  b 3b
.balign 4
success_args: .word 0x20026, 0
failure_args: .word 0x20026, 1
