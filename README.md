# server_video_downloader

Downloads the first available recording from each configured store folder on the remote server.

## Setup

Create `config.yaml` in this directory:

```yaml
destination: /media/external/work/clients/dava_india
remote_base: /home/ubuntu/workspace/mediamtx/recordings
ssh_host: rtsp_auth
```

Create `davaindia.txt` in this directory with one store folder name per line.

Both files are ignored by git because they are local run configuration.

## Run

```bash
./download.sh
```

Logs are written to `logs/rsync.log`, and the generated first-file map is written to `first_files.txt`.
