SRC_NAME = VNTS
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/vnts.sh /usr/bin/vnts.sh
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNTS_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnts /usr/bin/vnts
endif
