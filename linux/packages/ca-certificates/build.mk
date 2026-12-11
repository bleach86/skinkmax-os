# Mozilla's trusted certificate authorities, as curl's mk-ca-bundle
# extracts them from Mozilla's certdata.txt, by the SHA-256 curl publishes
# (cacert-2026-12-03.pem.sha256)
CA_CERTIFICATES_DATE := 2026-12-03
CA_CERTIFICATES_VER  := $(subst -,,$(CA_CERTIFICATES_DATE))
CA_CERTIFICATES_URL  := https://curl.se/ca/cacert-$(CA_CERTIFICATES_DATE).pem
CA_CERTIFICATES_SHA  := e356a5219f234da64b8589947e3a6f1ed9fc0906358c8d354d804bf3c0ff2f12

$(eval $(call tarball,ca-certificates,CA_CERTIFICATES,pem))

# The bundle in /usr/share/ca-certificates, where an upgrade replaces it,
# and where programs look for it: /etc/ssl/certs/ca-certificates.crt,
# Debian's and Alpine's bundle, and /etc/ssl/cert.pem, OpenSSL's own
# (its OPENSSLDIR, /etc/ssl), both links to it
$(P)/ca-certificates.stamp: $(B)/dl/ca-certificates-$(CA_CERTIFICATES_VER).pem
	rm -rf $(P)/ca-certificates
	mkdir -p $(P)/ca-certificates/usr/share/ca-certificates $(P)/ca-certificates/etc/ssl/certs
	cp $< $(P)/ca-certificates/usr/share/ca-certificates/cacert.pem
	ln -s ../../../usr/share/ca-certificates/cacert.pem $(P)/ca-certificates/etc/ssl/certs/ca-certificates.crt
	ln -s certs/ca-certificates.crt $(P)/ca-certificates/etc/ssl/cert.pem
	touch $@
$(eval $(call package,ca-certificates,$(CA_CERTIFICATES_VER),r0,Mozilla's trusted certificate authorities,\
	MPL-2.0,https://curl.se/docs/caextract.html))
