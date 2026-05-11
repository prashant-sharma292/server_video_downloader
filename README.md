# server_video_downloader

Downloads the first available recording from each configured store folder on the remote server.

## Setup

Create `config.yaml` in this directory:

```yaml
destination: /media/external/work/clients/dava_india
store_list: davaindia.txt
remote_base: /home/ubuntu/workspace/mediamtx/recordings
ssh_host: rtsp_auth
```

Create the file named by `store_list` in this directory with one store folder name per line.
For example, use `davaindia.txt` for Dava India stores or `cfs.txt` for another store group.

The config file and all `.txt` store-list files are ignored by git because they are local run configuration.

## Run

```bash
./download.sh
```

Logs are written to `logs/rsync.log`, and the generated first-file map is written to `first_files.txt`.

To check config parsing without downloading anything:

```bash
./download.sh --check-config
```
