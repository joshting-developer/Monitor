mkdir -p ./grafana_data
chmod -R 777 ./grafana_data

mkdir -p ./prometheus_data
chmod -R 777 ./prometheus_data

mkdir -p ./logs
chmod -R 777 ./logs

mkdir -p ./loki_data/chunks
mkdir -p ./loki_data/index
mkdir -p ./loki_data/index_cache
chmod -R 777 ./loki_data

mkdir -p ./loki_wal
chmod -R 777 ./loki_wal