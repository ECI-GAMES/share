# Standalone Jekyll runtime image.
# Site files are supplied at runtime through a bind mount; this image does not
# depend on the repository layout or on a src directory.
FROM ruby:3.3-bookworm

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    JEKYLL_ENV=development

WORKDIR /site

# Install the GitHub Pages dependency set globally so the mounted site does not
# need to provide its own Ruby environment or Gemfile.
RUN apt-get update \
    && apt-get install --yes --no-install-recommends build-essential git \
    && gem install --no-document github-pages jekyll-remote-theme jekyll-include-cache \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 4000

# The polling flag makes file changes reliable when the site is bind-mounted
# from Windows. Mount any Jekyll site at /site to use this image.
ENTRYPOINT ["jekyll"]
CMD ["serve", "--host=0.0.0.0", "--port=4000", "--livereload", "--force_polling"]
