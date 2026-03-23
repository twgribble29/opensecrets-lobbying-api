FROM rocker/r-ver:4.3.1

# Install system dependencies including ICU
RUN apt-get update && apt-get install -y \
    libsqlite3-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libsodium-dev \
    libicu-dev \
    && rm -rf /var/lib/apt/lists/*

# Install stringi from source first to avoid ICU mismatch
RUN Rscript -e "install.packages('stringi', repos='https://cloud.r-project.org', type='source')"

# Install remaining packages
RUN Rscript -e "install.packages(c('DBI', 'RSQLite', 'plumber'), repos='https://cloud.r-project.org')"

# Set working directory
WORKDIR /app

# Copy API files
COPY plumber.R .
COPY opensecrets_api.sqlite .

# Expose port
EXPOSE 7860

# Run the API
CMD ["Rscript", "-e", "pr <- plumber::plumb('plumber.R'); pr$run(host='0.0.0.0', port=7860)"]
