FROM rocker/r-ver:4.3.1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libsqlite3-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libsodium-dev \
    && rm -rf /var/lib/apt/lists/*

# Install R packages one at a time for clearer error output
RUN Rscript -e "install.packages('DBI', repos='https://cloud.r-project.org', dependencies=TRUE)"
RUN Rscript -e "install.packages('RSQLite', repos='https://cloud.r-project.org', dependencies=TRUE)"
RUN Rscript -e "install.packages('plumber', repos='https://cloud.r-project.org', dependencies=TRUE)"

# Set working directory
WORKDIR /app

# Copy API files
COPY plumber.R .
COPY opensecrets_api.sqlite .

# Expose port
EXPOSE 7860

# Run the API
CMD ["Rscript", "-e", "pr <- plumber::plumb('plumber.R'); pr$run(host='0.0.0.0', port=7860)"]
