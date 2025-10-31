# 效能 與 Log 紀錄與監控
- https://grafana.muki001.com
- 帳號密碼在`discord`的`伺服器相關處理`的`討論串`內

## 服務用途 (參考docker-compose.yml)
### 顯示
- grafana - 圖形化儀表板 顯示數據
- grafana-image-renderer - 數據擷圖渲染器
### 蒐集 & 數據提供
- prometheus - 資源 儲存與搜集器
- loki - Log 儲存與搜集器
### 監控 & 發送
- cadvisor - Docker 容器資源使用狀況監測
- promtail - Log 讀取與發送器

## 部屬參考
- Grafana & Grafana-render & Loki 建議部屬在同 server
- promtail 部屬在 AP 中, 並將 log 發送給 Loki 服務
- cadvisor 部屬在 AP 中, 由 prometheus 服務到指定 port 撈取 metrics, 需注意對外連線
- prometheus 可部屬在 AP 或 grafana機 中, grafana 內部再輸入 domain:host 去撈取, 需注意對外連線

## 服務啟動 (docker swarm模式, 可根據需求調整為compose模式)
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