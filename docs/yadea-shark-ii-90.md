# 雅迪白鲨二代 90 iOS 投屏测试版

## 连接与校准

1. 在白鲨二代 90 上开启投屏，先让 iPhone 加入仪表的 Wi-Fi。如果原厂 App 已占用投屏，退出原厂投屏后保持 iPhone 连在同一个仪表热点。
2. 在 CarWithin 的「设置 → 当前输出 → 雅迪」选择「雅迪白鲨二代 90（实验）」。默认连接地址为 `192.168.7.1`。如果仪表热点的路由器地址不同，可以在「输出设置 → 仪表 IP 地址」填写实际地址。
3. 回到「本机 CarPlay」首页，点「发送测试图案」。校准图用边框检查裁切、用圆形检查拉伸、用移动标记检查画面是否持续更新。看到仪表出画后点「停止测试图案」。
4. 启动本机 CarPlay。必要时在「设置 → 输出设置 → CarPlay 显示区域」保存此车型的边距，并重新启动 CarPlay。由 iPhone 操作 CarPlay。源码测试包需要另行签名并安装，启动本机 CarPlay 需要已授权的 MFi 配件身份。测试图可以独立发送。[构建和安装说明](../SOURCE-BUILD.md)

CarPlay 初始画布为 960×384。JPEG 输出按仪表回报的尺寸和帧率生成，并保持画面比例。首页状态和日志会记录仪表回报规格，便于判断不同固件是否使用相同的显示区域。

## 验证范围

实验档包含白鲨二代 90 和通用雅迪 4.3、5、6、7 寸档。白鲨二代 90 的首轮实车验收需记录仪表固件版本，并逐项验证校准图、CarPlay 导航布局、手机锁屏续投、仪表断电重连和声音路径。车把控制、独立骑行表盘和 Android 雅迪输出暂无此分支的实车实现。

[车型官方配置](https://yadea.com.cn/mob/model-details/sharkII/)确认支持投屏导航，[90-M 公开配置](https://g.pconline.com.cn/product/electrombile/pk_2861611.html)列出 6 寸 TFT。画布规格参考 [YadaFlow iOS 1.0.2](https://github.com/BanananaKK/YadaFlow/releases/tag/YadaFlow_iOS_1.0.2)，握手和 JPEG 封包字段参考 [korzhao 的雅迪协议说明](https://github.com/korzhao/CarWithin/blob/1405ad0e8d5b8ce6f17e99cb4c8faf52bf6bb228/docs/yadea-adaptation.md)及其注明的 [HyperCar](https://github.com/fw867/hypercar)。本分支使用 CarWithin 现有声明式协议引擎和 UI。
