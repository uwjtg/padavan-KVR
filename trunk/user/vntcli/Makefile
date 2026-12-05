SRC_NAME = VNT-CLI
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/vnt.sh /usr/bin/vnt.sh
	@if [ -f $(THISDIR)/bin/vnt-cli ]; then $(ROMFSINST) -p +x $(THISDIR)/bin/vnt-cli /usr/bin/vnt-cli; fi

