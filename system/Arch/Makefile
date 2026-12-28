REPO_ROOT := $(abspath ../..)
# only ask Galaxy when something is missing
GALAXY := ansible-galaxy collection install -r requirements.yml
PLAYBOOK := cd ansible && { $(GALAXY) --offline 2>/dev/null || $(GALAXY); } && ansible-playbook site.yml
BECOME_FLAG := $(if $(filter 1,$(IN_DOCKER)),,--ask-become-pass)
# COLLECTIONS=dir: collections to use in the test container
COLLECTIONS_FLAG := $(if $(COLLECTIONS),-v $(abspath $(COLLECTIONS)):/collections:ro -e ANSIBLE_COLLECTIONS_PATH=/collections)

.PHONY: help arch dry lint test dev clean

help:
	@echo "  arch   - apply the playbook"
	@echo "  dry    - ansible --check --diff on this machine"
	@echo "  lint   - ansible-lint"
	@echo "  test   - dry, inside the Arch container (docker)"
	@echo "  dev    - shell in that container, repo bind-mounted at ~/Projects/dotfiles"
	@echo "  clean  - remove ./build (AUR builds)"

arch:
	$(PLAYBOOK) $(BECOME_FLAG)
	-./hyprpm.sh

dry:
	$(PLAYBOOK) $(BECOME_FLAG) --check --diff

lint:
	cd ansible && ansible-lint

test:
	docker build --pull -f docker/Arch.Dockerfile --target ci -t dotfiles-test-arch $(REPO_ROOT)
	docker run --rm $(COLLECTIONS_FLAG) dotfiles-test-arch make -C system/Arch dry IN_DOCKER=1

dev:
	docker build --pull -f docker/Arch.Dockerfile --target dev -t dotfiles-dev-arch $(REPO_ROOT)
	docker run --rm -it -v $(REPO_ROOT):/home/ak/Projects/dotfiles dotfiles-dev-arch bash

clean:
	rm -rf build
