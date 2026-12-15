# MySQL backup and restore drill

A Bash script for a small InnoDB practice database. Each run writes a compressed dump and SHA-256 checksum into a private staging folder. The folder becomes visible under its final name only after the pipeline succeeds.

Use Linux with Bash, GNU coreutils, gzip and MySQL 8 client tools. Configure local client credentials outside the repository. Use a test account with permission to dump the sample tables. Never put passwords on the command line.

    backup=$(bash backup.sh library_lab)
    echo "$backup"
    bash verify.sh "$backup"

The default location is ~/mysql-lab-backups. A checksum checks file integrity. To test the data, restore only a trusted dump into a new empty local database. Stop if creation fails. Run the following in Bash.

    set -o pipefail
    mysql -e 'CREATE DATABASE library_restore' &&
      gzip -dc "$backup/data.sql.gz" | mysql library_restore &&
      mysql library_restore -e 'SELECT COUNT(*) FROM loans'

The companion library seed should return 3. Compare the original and restored reports too. Never restore over the source. The dump is compressed, not encrypted. Keep it private. No retention policy is applied.

For daily automation, replace the path below with the full script path in your user crontab after testing manually. Check the log and available disk space regularly.

    0 2 * * * /bin/bash /absolute/path/backup.sh library_lab >> "$HOME/backup-lab.log" 2>&1
