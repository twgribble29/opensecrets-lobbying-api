FROM rocker/plumber

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libsqlite3-dev \
    && rm -rf /var/lib/apt/lists/*

# Install additional R packages
RUN Rscript -e "install.packages(c('DBI', 'RSQLite'), repos='https://cloud.r-project.org')"

# Set working directory
WORKDIR /app

# Copy API files
COPY plumber.R .
COPY opensecrets_api.sqlite .

# Expose port
EXPOSE 7860

# Run the API
CMD ["Rscript", "-e", "pr <- plumber::plumb('plumber.R'); pr$run(host='0.0.0.0', port=7860)"]
