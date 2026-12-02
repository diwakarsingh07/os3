#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <stdint.h>

typedef struct {
    uint64_t user, nice, sys, idle, iowait, irq, softirq, steal;
} cpu_times_t;

static int read_cpu(cpu_times_t *t) {
    FILE *f = fopen("/proc/stat", "r");
    if (!f) return -1;
    int n = fscanf(f, "cpu  %lu %lu %lu %lu %lu %lu %lu %lu",
                   &t->user, &t->nice, &t->sys, &t->idle,
                   &t->iowait, &t->irq, &t->softirq, &t->steal);
    fclose(f);
    return (n >= 4) ? 0 : -1;
}

static double calc_cpu_pct(const cpu_times_t *a, const cpu_times_t *b) {
    uint64_t idle_a = a->idle + a->iowait;
    uint64_t idle_b = b->idle + b->iowait;
    uint64_t tot_a = a->user + a->nice + a->sys + idle_a + a->irq + a->softirq + a->steal;
    uint64_t tot_b = b->user + b->nice + b->sys + idle_b + b->irq + b->softirq + b->steal;
    uint64_t dt = tot_b - tot_a;
    uint64_t di = idle_b - idle_a;
    return dt ? (100.0 * (double)(dt - di) / (double)dt) : 0.0;
}

static void read_mem(uint64_t *total_mb, uint64_t *used_mb) {
    FILE *f = fopen("/proc/meminfo", "r");
    *total_mb = *used_mb = 0;
    if (!f) return;
    char key[64];
    uint64_t val = 0, mem_tot = 0, mem_avail = 0;
    while (fscanf(f, "%63s %lu kB", key, &val) == 2) {
        if (strcmp(key, "MemTotal:") == 0) mem_tot = val;
        else if (strcmp(key, "MemAvailable:") == 0) mem_avail = val;
    }
    fclose(f);
    *total_mb = mem_tot / 1024;
    *used_mb = (mem_tot > mem_avail) ? (mem_tot - mem_avail) / 1024 : 0;
}

static double read_temp_c(void) {
    FILE *f = fopen("/sys/class/thermal/thermal_zone0/temp", "r");
    if (!f) return -1.0;
    long millideg = 0;
    if (fscanf(f, "%ld", &millideg) != 1) millideg = -1000;
    fclose(f);
    return (double)millideg / 1000.0;
}

static void read_net(uint64_t *rx_bytes, uint64_t *tx_bytes) {
    FILE *f = fopen("/proc/net/dev", "r");
    *rx_bytes = *tx_bytes = 0;
    if (!f) return;
    char line[512];
    if (!fgets(line, sizeof(line), f) || !fgets(line, sizeof(line), f)) {
        fclose(f);
        return;
    }
    while (fgets(line, sizeof(line), f)) {
        char iface[64];
        uint64_t r, t, d;
        if (sscanf(line, " %63[^:]: %lu %lu %lu %lu %lu %lu %lu %lu %lu",
                   iface, &r, &d, &d, &d, &d, &d, &d, &d, &t) >= 10) {
            if (strcmp(iface, "lo") != 0) {
                *rx_bytes += r;
                *tx_bytes += t;
            }
        }
    }
    fclose(f);
}

static int count_tcp_sockets(void) {
    FILE *f = fopen("/proc/net/tcp", "r");
    if (!f) return 0;
    char line[512];
    int count = -1;
    while (fgets(line, sizeof(line), f)) count++;
    fclose(f);
    return count > 0 ? count : 0;
}

int main(void) {
    cpu_times_t prev_cpu = {0}, curr_cpu = {0};
    uint64_t prev_rx = 0, prev_tx = 0, curr_rx = 0, curr_tx = 0;

    read_cpu(&prev_cpu);
    read_net(&prev_rx, &prev_tx);

    while (1) {
        sleep(1);
        read_cpu(&curr_cpu);
        read_net(&curr_rx, &curr_tx);

        double cpu = calc_cpu_pct(&prev_cpu, &curr_cpu);
        uint64_t mem_tot = 0, mem_used = 0;
        read_mem(&mem_tot, &mem_used);
        double temp = read_temp_c();
        int tcp_socks = count_tcp_sockets();

        uint64_t rx_kbps = (curr_rx >= prev_rx) ? (curr_rx - prev_rx) / 1024 : 0;
        uint64_t tx_kbps = (curr_tx >= prev_tx) ? (curr_tx - prev_tx) / 1024 : 0;

        printf("{\"cpu_pct\":%.1f,\"ram_used_mb\":%lu,\"ram_total_mb\":%lu,"
               "\"temp_c\":%.1f,\"rx_kbps\":%lu,\"tx_kbps\":%lu,\"tcp_sockets\":%d}\n",
               cpu, mem_used, mem_tot, temp, rx_kbps, tx_kbps, tcp_socks);
        fflush(stdout);

        prev_cpu = curr_cpu;
        prev_rx = curr_rx;
        prev_tx = curr_tx;
    }
    return 0;
}
