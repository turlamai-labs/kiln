/* Experimental Cortex-M4 startup, synthetic memory map only. */
.syntax unified
.cpu cortex-m4
.thumb
.section .isr_vector,"a",%progbits
.balign 128
.global kiln_vectors
kiln_vectors:
.word __stack_top
.word Reset_Handler
.word Fault_Handler
.word Fault_Handler
.word Fault_Handler
.word Fault_Handler
.word Fault_Handler
.word 0,0,0,0
.word Fault_Handler
.word Fault_Handler
.word 0
.word Fault_Handler
.word Fault_Handler
.section .text.Reset_Handler,"ax",%progbits
.global Reset_Handler
.type Reset_Handler,%function
.thumb_func
Reset_Handler:
  cpsid i
#ifdef KILN_QEMU_TEST
  /* Seed RAM before initialization so zeroed emulator RAM cannot mask a bug. */
  ldr r0, =kiln_data_probe
  movs r1, #0
  str r1, [r0]
  ldr r0, =__bss_start
  ldr r2, =__bss_end
  mvns r1, r1
7:
  cmp r0, r2
  bhs 8f
  str r1, [r0], #4
  b 7b
8:
#endif
  ldr r0, =__data_load
  ldr r1, =__data_start
  ldr r2, =__data_end
1:
  cmp r1, r2
  bhs 2f
  ldr r3, [r0], #4
  str r3, [r1], #4
  b 1b
2:
  ldr r1, =__bss_start
  ldr r2, =__bss_end
  movs r3, #0
3:
  cmp r1, r2
  bhs 4f
  str r3, [r1], #4
  b 3b
4:
#ifdef KILN_QEMU_TEST
  bl kiln_test_initialized
#endif
  bl kiln_entry
  ldr r1, =kiln_result
  str r0, [r1]
  ldr r1, =kiln_done
  movs r0, #1
  dmb
  str r0, [r1]
#ifdef KILN_QEMU_TEST
  bl kiln_test_finished
#endif
5:
  b 5b
.size Reset_Handler, .-Reset_Handler
.global Fault_Handler
.type Fault_Handler,%function
.thumb_func
Fault_Handler:
  cpsid i
6:
  b 6b
.size Fault_Handler, .-Fault_Handler
.section .bss.kiln_observation,"aw",%nobits
.balign 4
.global kiln_result
kiln_result: .space 4
.global kiln_done
kiln_done: .space 4
/* Nonempty data fixture for layout evidence. */
.section .data.kiln_probe,"aw",%progbits
.balign 4
.global kiln_data_probe
kiln_data_probe: .word 0x12345678
