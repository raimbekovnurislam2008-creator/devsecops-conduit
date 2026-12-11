# First Compose release (Lesson 08)

The production playbook intentionally refuses to switch a legacy PostgreSQL installation until the owner has migrated its data. This prevents an empty container database from replacing the live application. Do not merge the release PR until migration and registry access are verified. The existing Actions secret name is retained.

Follow [Lesson 08, Mission 1 and Mission 2](../lessons/08.md#mission-2--the-database-moves-in-50-minutes) on the existing Azure VM using the last successful image SHA from main. Schedule a maintenance window. Before starting, inspect the existing services and containers. If the previous systemd services are still running, stop the old API and frontend before migrating (leave PostgreSQL running until the backup/restore succeeds). Back up the old database to a protected file, verify the backup, and follow the lesson's database restore steps. Do not delete the old database or any volume.

Confirm that the new Compose database contains the same data (compare article/user counts), the original articles can be opened, and all Compose services are healthy. Disable the old PostgreSQL and legacy app services only after verification. Then create the marker on the VM:

```bash
sudo install -m 0600 /dev/null /etc/conduit/compose-migrated
sudo docker compose -f /opt/conduit/compose.yaml ps
```

The marker is an operator assertion, not a substitute for migration. Never create it before verifying the restore. Keep the backup and original database for rollback. After merging, the pipeline will build and push the exact commit images, run Ansible, and verify the API revision. Check the Actions log. If registry access or SSH fails, fix it without publishing credentials. Do not expose database or API ports publicly.
