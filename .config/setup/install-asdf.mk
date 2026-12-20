install-asdf:
	brew install -yq asdf
	asdf plugin add nodejs
	asdf plugin add python
	asdf plugin add terraform
	asdf install

