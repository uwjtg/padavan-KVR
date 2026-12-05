SRC_NAME = VNTS
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/vnts.sh /usr/bin/vnts.sh
	@if [ -f $(THISDIR)/bin/vnts ]; then $(ROMFSINST) -p +x $(THISDIR)/bin/vnts /usr/bin/vnts; fi

