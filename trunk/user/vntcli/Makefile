SRC_NAME = VNT-CLI
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/vnt.sh /usr/bin/vnt.sh
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNTCLI_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnt-cli /usr/bin/vnt-cli
endif
