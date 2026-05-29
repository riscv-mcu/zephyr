/*
 * SPDX-License-Identifier: Apache-2.0
 */

#include <zephyr/offsets.h>
#include <zephyr/toolchain.h>
#include <zephyr/arch/riscv/irq.h>

#ifdef CONFIG_64BIT
	/* register-wide load/store based on ld/sd (XLEN = 64) */

	.macro lr, rd, mem
	ld \rd, \mem
	.endm

	.macro sr, rs, mem
	sd \rs, \mem
	.endm

#else
	/* register-wide load/store based on lw/sw (XLEN = 32) */

	.macro lr, rd, mem
	lw \rd, \mem
	.endm

	.macro sr, rs, mem
	sw \rs, \mem
	.endm

#endif

/* Exports */
#ifdef CONFIG_RISCV_SOC_CONTEXT_SAVE
GTEXT(__soc_save_context)
GTEXT(__soc_restore_context)
#endif

#ifdef CONFIG_RISCV_SOC_CONTEXT_SAVE

SECTION_FUNC(exception.other, __soc_save_context)

	ret

SECTION_FUNC(exception.other, __soc_restore_context)

	/*
	 * For Nuclei ECLIC, the interrupt level (mintstatus.MIL) is restored
	 * from the previous interrupt level (mcause.MPIL) only if
	 * mcause.interrupt is set when executing MRET.
	 *
	 * After a context switch, the ESF on the stack may belong to a
	 * different thread whose saved mcause has interrupt=0 (e.g. from
	 * an ecall). This causes MRET to NOT restore MIL, leaving it
	 * stuck at the level set by __soc_handle_all_irqs (often 0xFF).
	 *
	 * Fix: always set the interrupt bit in the saved mcause so that
	 * MRET always restores MIL from MPIL.
	 */
	addi a0, a0, -__struct_arch_esf_soc_context_OFFSET
	lr t0, __struct_arch_esf_mcause_OFFSET(a0)
	li t1, 1 << RISCV_MCAUSE_IRQ_POS
	or t0, t0, t1
	sr t0, __struct_arch_esf_mcause_OFFSET(a0)

	ret

#endif /* CONFIG_RISCV_SOC_CONTEXT_SAVE */
