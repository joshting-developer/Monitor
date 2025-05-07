# README

- https://grafana.muki001.com/?orgId=1

## 結構
### 儀錶板
- Grafana - port:9093
- Grafana-image-renderer
### Docker 資源監測
- prometheus - port:9090
- cadvisor - port:9092
### Log 蒐集
- loki - port:9094
- promtail

## 服務啟動
- 建立掛載資料夾
```
sh start.sh
```
- 建立對外網路
```
docker network create external-net --driver=overlay
```
- 透過　docker swarm 啟動服務
```
docker stack deploy -c docker compose.yml monitor
```