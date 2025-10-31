# 🧭 效能與 Log 紀錄監控系統

> **系統網址**：🔗 [https://grafana.muki001.com](https://grafana.muki001.com)
> **帳號密碼**：請至 Discord →「伺服器相關處理」→「討論串」查看

---

## 📘 系統架構概覽

本系統由多個容器組成，主要分為三層：
**顯示層（Dashboard）**、**收集層（Collector）**、**監控層（Agent）**。

```text
每台應用伺服器（AP）
 ├─ promtail：發送 Log → Loki
 └─ cadvisor：提供容器資源 → Prometheus

中央監控主機（grafana.muki001.com）
 ├─ grafana：可視化儀表板
 ├─ grafana-image-renderer：報表圖片渲染
 ├─ prometheus：接收 Metrics（CPU、RAM、容器狀態）
 └─ loki：接收 Log（Nginx、Laravel、System log）
```

---

## 🧩 服務說明（對應 `docker-compose.yml`）

| 分類      | 服務名稱                     | 說明                  |
| ------- | ------------------------ | ------------------- |
| **顯示層** | `grafana`                | 可視化圖表與監控平台          |
|         | `grafana-image-renderer` | Grafana 圖片渲染器（報表擷圖） |
| **收集層** | `prometheus`             | Metrics 儲存與搜集器      |
|         | `loki`                   | Log 儲存與搜集器          |
| **監控層** | `cadvisor`               | 監控容器 CPU、RAM、網路、磁碟  |
|         | `promtail`               | Log 收集與發送至 Loki     |

---

## 🏗️ 部屬建議架構

| 類別                        | 建議部署位置         | 說明                                   |
| ------------------------- | -------------- | ------------------------------------ |
| Grafana / Renderer / Loki | **中央監控主機**     | 同機部署，避免跨網延遲                          |
| Promtail                  | **每台 AP 主機**   | 負責發送 Log 至 Loki                      |
| cAdvisor                  | **每台 AP 主機**   | 被 Prometheus 抓取容器資訊                  |
| Prometheus                | **可放中央主機或 AP** | Grafana 透過 domain:port 存取 Prometheus |

---

## 🚀 部屬流程（Docker Swarm 模式）

### 🧰 前置準備

確保主機已啟用 Docker Swarm 模式：

```bash
docker swarm init
```

### 1️⃣ 建立資料夾（初次執行才需要）

```bash
sh start.sh
```

> 此腳本會建立掛載資料夾：
>
> * `prometheus_data/`
> * `grafana_data/`
> * `loki_data/`
> * `loki_wal/`

---

### 2️⃣ 建立 Overlay 網路（跨節點通訊）

```bash
docker network create external-net --driver=overlay
```

> `external-net`：Grafana / Loki / Prometheus 共用
> `internal-net`：容器內部通訊，不對外開放

---

### 3️⃣ 啟動服務 Stack

```bash
docker stack deploy -c docker-compose.yml monitor
```

> ✅ 若僅在單台主機執行，也可使用 Compose 模式：
>
> ```bash
> docker compose up -d
> ```

---

## 🧰 常用維運指令

| 操作               | 指令                                                      |
| ---------------- | ------------------------------------------------------- |
| 查看容器狀態           | `docker ps`                                             |
| 查看特定容器 log       | `docker logs -f grafana`                                |
| 檢查 Prometheus 目標 | 打開 [http://主機IP:9090/targets](http://主機IP:9090/targets) |
| 重啟 Grafana       | `docker compose restart grafana`                        |
| 停止所有服務           | `docker compose down`                                   |

---

## 🩺 故障排查指引

| 問題                   | 可能原因                    | 解決方式                                           |
| -------------------- | ----------------------- | ---------------------------------------------- |
| Grafana 無法開啟         | Port 被佔用 / container 掛掉 | 檢查 `docker ps` 狀態、重啟 grafana                   |
| Prometheus 無數據       | target 未連線              | 確認 `/targets` 頁面、檢查 cAdvisor 通訊                |
| Log 無法顯示             | Promtail 未啟動或配置錯誤       | `docker logs -f promtail` 檢查                   |
| Disk 滿               | Log / Metrics 堆積        | 清理資料夾：`prometheus_data`、`loki_data`、`loki_wal` |
| Grafana Dashboard 空白 | Data Source 未設定         | 登入 Grafana → 設定 Loki / Prometheus URL          |

---

## 🧾 結構化說明圖（視覺版）

```mermaid
graph TD
  subgraph AP Server
    P1[promtail\n傳送 Log → Loki]
    C1[cAdvisor\n提供 Metrics → Prometheus]
  end

  subgraph Monitor Server (grafana.muki001.com)
    G1[Grafana\n顯示圖表 / Log]
    R1[Grafana Image Renderer\n渲染圖表]
    L1[Loki\n儲存 Log]
    M1[Prometheus\n儲存 Metrics]
  end

  P1 --> L1
  C1 --> M1
  M1 --> G1
  L1 --> G1
  G1 --> R1
```

---

## 🧱 資料夾結構

```bash
monitor/
├── docker-compose.yml
├── start.sh
├── prometheus.yml
├── loki-config.yml
├── promtail-config.yml
├── grafana_data/
├── prometheus_data/
├── loki_data/
└── loki_wal/
```

---

## 🧩 附註

* 所有容器均有資源限制設定（記憶體與 CPU）
* 若要新增節點：

  * 確保 Swarm 加入 network `external-net`
  * 新節點上安裝 `promtail` 與 `cadvisor`
  * 更新 `prometheus.yml` 以加入新 target

---
