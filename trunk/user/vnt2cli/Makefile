SRC_NAME = VNT2-CLI
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/vnt2.sh /usr/bin/vnt2.sh
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNT2WEB_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_web /usr/bin/vnt2_web
	$(ROMFSINST) -s /etc/storage/device_id /usr/bin/device_id
endif
ifneq ($(CONFIG_FIRMWARE_INCLUDE_VNT2CLI_BIN),y)
ifneq ($(CONFIG_FIRMWARE_INCLUDE_VNT2CLIMINI_BIN),y)
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNT2WEB_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/vnt2_cli.sh /usr/bin/vnt2_cli
	$(ROMFSINST) $(THISDIR)/bin/vnt2_cli_mini.gz /usr/bin/vnt2_cli_mini.gz
endif
endif
endif
ifeq ($(CONFIG_FIRMWARE_INCLUDE_VNT2CTRL_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/vnt2_ctrl /usr/bin/vnt2_ctrl
endif
