SRC_NAME = CloudFlared
THISDIR = $(shell pwd)

all:

extract_test:

config_test:
clean:

romfs:
	$(ROMFSINST) $(THISDIR)/cloudflared.sh /usr/bin/cloudflared.sh
ifeq ($(CONFIG_FIRMWARE_INCLUDE_CLOUDFLARED_BIN),y)
	$(ROMFSINST) -p +x $(THISDIR)/bin/cloudflared /usr/bin/cloudflared
endif
