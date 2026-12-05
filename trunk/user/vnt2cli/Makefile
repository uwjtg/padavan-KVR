SRC_NAME = VNT2-CLI
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/vnt2.sh /usr/bin/vnt2.sh
	@if [ -f $(THISDIR)/bin/vnt2_cli ]; then $(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_cli /usr/bin/vnt2_cli; fi
	@if [ -f $(THISDIR)/bin/vnt2_ctrl ]; then $(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_ctrl /usr/bin/vnt2_ctrl; fi
