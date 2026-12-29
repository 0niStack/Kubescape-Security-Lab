CLUSTER := kubescape-lab
CTX     := kind-$(CLUSTER)
K       := kubectl --context $(CTX)
SCAN    := kubescape scan framework nsa,mitre --kube-context $(CTX) --include-namespaces lab
THRESHOLD ?= 80

.PHONY: up deploy scan fix rescan gate clean

up:
	kind create cluster --name $(CLUSTER) --config kind-config.yaml

deploy:
	$(K) apply -f insecure/app.yaml
	$(K) -n lab rollout status deploy/web-app --timeout=180s

scan:
	mkdir -p reports
	$(SCAN) --verbose
	$(SCAN) --format json --output reports/before.json

fix:
	$(K) apply -f fixed/app.yaml
	$(K) -n lab rollout status deploy/web-app --timeout=180s

rescan:
	mkdir -p reports
	$(SCAN) --verbose
	$(SCAN) --format json --output reports/after.json

gate:
	kubescape scan framework nsa fixed/ --compliance-threshold $(THRESHOLD)

clean:
	kind delete cluster --name $(CLUSTER)
	rm -rf reports
