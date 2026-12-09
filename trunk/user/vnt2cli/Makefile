SRC_NAME = VNT2-CLI
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/vnt2.sh /usr/bin/vnt2.sh
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNT2CLI_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_cli /usr/bin/vnt2_cli
endif
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNT2CLIMINI_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_cli_mini /usr/bin/vnt2_cli_mini
endif
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNT2CTRL_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_ctrl /usr/bin/vnt2_ctrl
endif
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNT2WEBMINI_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_web_mini /usr/bin/vnt2_web_mini
endif
