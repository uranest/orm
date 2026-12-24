# orm
# Native C libraries for this ura package: sqlite and postgres, through @/db.

DEPS ?= $(HOME)/.ura/deps
.PHONY: all native check clean help

all: native

help:
	@echo "make         install sqlite and postgres C libraries if they are missing"
	@echo "make check   report os, arch, and whether the libraries are present"
	@echo "make clean   drop native copies in the drivers"

native:
	@$(MAKE) -C "$(DEPS)/db@0.0.1" native

check:
	@$(MAKE) -C "$(DEPS)/db@0.0.1" check

clean:
	@$(MAKE) -C "$(DEPS)/db@0.0.1" clean
