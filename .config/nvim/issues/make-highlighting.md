# Make recipe highlighting stops at blank lines and conditionals

Neovim’s built-in `make.vim` loses track of valid GNU Make recipes when a blank line or a conditional directive interrupts them. Reproduced on Neovim 0.13.0 with `--clean`, for both `Makefile` and `repro.mk`.


## Minimal reproduction

Save this as `Makefile`. The recipe lines must start with literal tabs; leave the blank lines empty.

```make
blank-between:
	@echo before

	@echo after
blank-first:

	@echo first
conditional:
ifeq (x,x)
	@echo inside
endif
	@echo after-endif
```

1. Run `make -B -n -f Makefile blank-between blank-first conditional`. GNU Make prints all five commands.
2. Run `nvim --clean Makefile`. Put the cursor on `echo` in each recipe line and run `:Inspect`.

**Expected:** All five commands receive `makeCommands` highlighting.
**Actual:** Only `echo before` receives it. `ifeq` and `endif` still receive `makePreCondit`. Forcing `g:make_flavor = 'gnu'` does not fix the conditional case.


## What we know

- Between commands, an empty line explicitly ends the `makeCommands` region (`end="^$"`).
- Before the first command, the target rule uses `skipnl`, not `skipempty`, so the region never starts.
- Conditional directives are highlighted separately but don’t preserve the recipe context. [GNU Make explicitly allows rules to cross conditional boundaries](https://www.gnu.org/software/make/manual/html_node/Conditional-Example.html).
