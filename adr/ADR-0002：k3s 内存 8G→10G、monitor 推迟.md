ADR-0002：k3s 内存 8G→10G、monitor 推迟
## 背景

* 12-11 `available` 11G（可用内存），k3s 10G + monitor 4G \= 14G 放不下；
* 12-13 关掉 Win10 后 `available` 回 18G

## 选项

* A. 三台全开（14G，放不下）
* B. k3s 8G + monitor 推迟
* C. k3s 10G + monitor 推迟
* D. 关现有 VM（101 Manjaro 12G）







## 决策

**k3s \= 10G；monitor 推迟到可观测性模块；内存紧张时先关 101，不降 k3s**



## 代价 / 可逆性

monitor 缺位期间排障靠命令行；常驻三台约 26G/31G 偏紧；可逆性高（内存可调、monitor 随时加），**重审触发条件：进入可观测性模块或出现 OOM/swap**