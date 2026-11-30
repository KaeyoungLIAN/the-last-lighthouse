# 灰湾港环境资产生产管线

灰湾港的环境资产使用 Blender 4.5 LTS 制作，按米导出 glTF 2.0 二进制文件。Godot 4.6.3 的 GL Compatibility 渲染器负责材质、场景组合和昼夜用光。首次制作或评审时，可以从港村东侧的制帆人住宅开始。它位于主岛平面坐标 `(-30, 36)`，也有单独的街景预览。[美术方向](ART_DIRECTION.md) · [资产清单](../game/assets/environment/ASSET_CATALOG.md) · [住宅预览场景](../game/scenes/environment/SCN_CoastalHouse_Review.tscn)

## 工程与资产位置

本项目的 Godot 根目录是 `game/`。可编辑源文件沿用仓库根目录下的 `art_source/`，制作软件和游戏分别读取自己的文件。

| 路径 | 用途 |
| --- | --- |
| `art_source/environment/<分类>/<资产 ID>.blend` | 可直接打开的环境源工程，场景属性保存资产 ID 和建模定义路径 |
| `art_source/environment/scripts/` | 生产入口、色板、网格构造、资产定义及清单工具 |
| `game/assets/environment/<分类>/<资产 ID>.glb` | 自包含导出模型，旁边的 `.import` 保存 Godot 导入设置 |
| `game/assets/environment/materials/` | 公共 Godot 材质和可平铺笔触纹理 |
| `game/assets/environment/shared/`、`tools/art/` | 引擎资源检查、分类拍摄和住宅观察工具 |
| `game/scenes/environment/` | 可用 F6 单独运行的环境预览 |
| `art_source/cast/`、`game/assets/cast/` | 可动角色与动物的建模源、原始工程和导出文件 |

早期工程在 `game/art/` 下分散存放了 48 个 GLB，配套的 9 个 Blender 文件位于 `art_source/` 顶层。当前游戏从新资产库加载模型。`game/art/` 仍用于天空、地面、图鉴、标题插画和灯塔特效。顶层的早期建模配方保留作历史参考。新资产从下述入口注册，避免生成到退役路径。

## 从脚本到实景

在仓库根目录打开 PowerShell，将下面的 `blender` 和 `godot` 指向已安装的可执行文件。构建脚本使用 Blender 自带的 Python。

```powershell
blender -b --python-exit-code 1 -P art_source/environment/scripts/build.py -- --list
blender -b --python-exit-code 1 -P art_source/environment/scripts/build.py -- ENV_House_Coastal_01
godot --headless --path game --import
godot --headless --path game --script res://assets/environment/shared/inspect_asset.gd -- res://assets/environment/architecture/houses/ENV_House_Coastal_01.glb
godot --path game res://scenes/environment/SCN_CoastalHouse_Review.tscn
```

普通构建会重建选中 ID 的源工程和 GLB。美术师手工修改并保存了 `.blend` 时，下一次用 `--export-only ENV_House_Coastal_01` 替换最后的资产参数，即可从该文件重新导出。调整色板时可单独执行 `--materials`。发布整库之前可在独立工作副本中执行 `--all`。

每项构建单独建立场景，检查网格、有限坐标和材质槽，打包纹理，导出 GLB，并检查导出的法线、顶点和外部文件依赖。终端输出以 `ASSET` 开头的记录，含尺寸边界、源三角面数、导出表面数和字节数。构建先写临时目录，通过检查后才替换该 ID 的成品。建模或导出失败时，`--python-exit-code 1` 会让命令返回非零状态。

## 首栋住宅

[Blender 工程](../art_source/environment/architecture/houses/ENV_House_Coastal_01.blend) · [GLB](../game/assets/environment/architecture/houses/ENV_House_Coastal_01.glb) · [住宅建模定义](../art_source/environment/scripts/ENV_House_Coastal_01.py)

制帆人住宅以突出街面的山墙和双烟道组织剪影。海绿色木框分隔石基与暖灰泥，拱形扇窗、挑檐和帆布雨棚围合入口。陶瓦顺弧形坡面逐排错缝铺设，屋顶的小船风向标、花箱和壁灯集中在街道看得见的位置。

| 项目 | 住宅规格 |
| --- | --- |
| 包围盒 | 宽约 6.39 m、深约 5.87 m、高约 6.27 m，包含挑檐、门廊及烟道 |
| 基准点 | 墙体中心投影的地面，Blender Z = 0，Godot Y = 0。整体包围盒因门廊突出而偏前 |
| 正面 | Blender −Y，Godot +Z。实例使用原生尺寸 |
| 入口 | 拱口宽约 1.13 m，从门槛到拱顶约 2.13 m。此住宅作为外景使用 |
| 碰撞 | 主世界放置时分别为主体、突出山墙、门廊、台阶设置简单盒体，保留附近街道的通行空间 |
| 源工程组织 | 墙壳与瓦、门窗、门廊、烟囱、花箱、制帆人标记分别编辑 |

## 材质与几何

`palette.py` 是公共色板的定义文件。木料用暖木、橡木、深木、海绿和浅绿涂漆。灰泥用奶油和象牙色，石材用海岸石和砂岩，屋面使用陶红、日晒浅陶、暗红与灰蓝瓦。铁件取低亮度冷灰，黄铜只出现在把手、灯具和风向标等小面积部件。玻璃的具体用色见住宅在清单中的材质列。

植被按草、鼠尾草绿、月桂绿和花色配色，沙土与浅水另设材质。公共纹理包含木纹、石层、灰泥、陶土、植被斑点和水纹六类笔触。Godot 将 GLB 对应材质槽关联到同名公共资源。游戏海面另用岸深、昼夜和浪线着色器驱动。树木、远景轮廓和动物等使用顶点颜料，可在较少表面内保留局部色差。[公共色板](../art_source/environment/scripts/palette.py) · [Godot 材质目录](../game/assets/environment/materials)

建筑应先确定层高、门宽和街道观察角度，再确定外轮廓与细节密度。以 Blender 的 Z 轴为上，场景单位设为米，普通建筑的主立面统一朝 −Y。船舵、风车轴、四肢、灯具和机关保留游戏脚本使用的具名节点与局部转轴。为实例化准备的单网格草木、岩石与道具，应同时在独立场景和实际 MultiMesh 布置中核对尺寸、颜色和远距离轮廓。

## 添加下一个资产

1. 在清单中检查同类资产，确定用途、观看距离、占地尺寸和轮廓差异。例如新的海滨住宅沿用 `architecture/houses`，新一类灌木可从 `nature/bushes` 开始。
2. 使用英文 ID，如 `ENV_House_Coastal_02`。在 `scripts/ENV_House_Coastal_02.py` 中提供模块级 `CATEGORY = "architecture/houses"` 和 `build()`。首个资产构建时会创建对应分类目录。同系列共享结构时，可在 `scripts/definitions/` 的模块中声明 `ASSETS` 映射及 `build(asset_id)`。
3. 在建模代码内通过 `palette.material("MAT_Wood_Warm")` 等名称取用已有材质。建筑截面、门窗、绳杆、植被或顶点色可复用 `architecture_mesh.py`、`coastal_forms.py` 和 `pigment_mesh.py`。给方向性木纹安排 UV，活动顶点色层导出为 `COLOR_0`。
4. 构建该 ID，核对终端的三角面数和边界，检查同名源文件、GLB 和导入设置。Godot 场景可直接实例化 GLB。
5. 执行 Godot 导入、资源检查和图像复核。先看轮廓、阴影与门窗比例，再近看接缝、法线、玻璃和纹理。在世界场景中检查朝向、地面接触、碰撞及昼夜状态。
6. 用标准 Python 执行 `python art_source/environment/scripts/catalog.py` 更新清单。实际导入、检查并看过当前模型后，执行 `python art_source/environment/scripts/catalog.py --record-viewed ENV_House_Coastal_02`。清单用模型及公共材质内容的摘要追踪复核状态。

## 复查与故障排查

- 在新电脑或干净检出中，先执行 `godot --headless --path game --import`。GLB 与同名 `.import` 需一起保存，导入缓存可由引擎重建。
- 标准笔触和颜色在 Blender 正常、Godot 中显白或过暗时，检查 Advanced Import 的外部材质映射、模型 UV、活动颜色层，以及场景是否有运行时材质覆盖。植被实例的着色器也会影响顶点色。
- 遇到材质重复、漏面或生成失败时，按终端报告定位资产 ID 与网格名，修正定义后重建该项。用 `--export-only` 保留手工修模。拱门、屋脊瓦、风向标、透明或发光部件需从多个方向查看。
- 住宅可按以下命令输出正面、门廊细节和背面三张实机图。批量拍摄时，向 `tools/art/capture_asset_views.gd` 传入图片目录和一组 `res://` 模型路径。逐张检查图像后，运行 `python tools/art/compose_asset_sheets.py 图片目录` 更新各个分类的图板。拍摄使用图形设备，合成使用 Python Pillow。
- 调整机关、角色关节或地标尺寸后，运行相应游戏回归。例如 `godot --headless --path game --fixed-fps 60 --script ../tests/progression.gd` 检查六区纹章、灯塔、修船和存档迁移。

```powershell
godot --path game --resolution 1280x720 --script ../tools/art/review_house.gd -- res://../build/art-review
```

[Blender 源文件说明](../art_source/environment/README.md) · [实际资产清单与分类图板](../game/assets/environment/ASSET_CATALOG.md)


## 本次交付与验收记录

| 检查项 | 本次结果 |
| --- | --- |
| 旧模型清理 | 已移除 48 个旧 GLB、对应导入设置及 9 个旧 Blender 工程。当前游戏资产目录中有 146 个新 GLB，每个均有同名 Blender 工程 |
| 环境库 | 122 项，其中建筑 37 项、港口 20 项、室内构件 1 项、自然 32 项、道具 32 项。完整 ID、源文件、导出位置、实际尺寸和材质见资产清单 |
| 角色与生物 | 24 项，涵盖守塔人、岛民、主岛敌人和六区动物。六区图鉴按新版模型重新绘制 |
| 共享材质 | 24 个公共材质资源、6 张笔触底纹。模型用共享色板，海面、道路灯和灯塔特效另有运行时着色器 |
| 可重建性 | 在独立目录执行完整构建。146 个重新生成的 GLB 与交付文件逐字节一致 |
| 引擎验收 | 以空导入缓存运行 Godot 4.6.3。146 个模型均已查看实机分类图，材质映射、坐标、法线与有纹理表面的 UV 检查通过 |
| 住宅 | 6 组可编辑网格，25,060 个源三角面、40 个导出表面、17 个共享材质，GLB 为 2,125,696 字节。已查看正面、背面、门廊和实际街道视角 |
| 实景与玩法 | 已查看灰湾港日出、白天、晚霞、蓝调和夜间。16 项专项回归通过，覆盖行走、图书馆交互、打捞、战斗、六区纹章、点灯和存档迁移 |
| 运行时美术 | 港村人字拼石路、住宅夜间窗光、街灯、手持装备和战斗提示已更新。日月沿游戏时钟移动。已实机查看标题、HUD 和岛图 |
| Windows 试玩 | 单文件版已通过图形启动检查，ZIP 解压后的 EXE 与单文件版逐字节相同 |

### 地貌与沿途布景

在仓库根目录调整路线后，可用 PowerShell 运行 `godot --headless --path game --script (Resolve-Path art_source/bake_road_survey.gd)`。生成的距离图每像素覆盖 0.375 米，控制实际路面宽度和边缘磨损。岩板、松砾与草叶笔触可用 `python art_source/ground_impressions.py` 重绘。[路面烘焙脚本](../art_source/bake_road_survey.gd) · [笔触源文件](../art_source/ground_impressions.py)

本岛的岬脊和六区的冰斗、礁台、玄武岩脊、沙漠台地、冰碛与林地坡脊直接改变地形网格的海拔。玩家脚下的高度来自同一份地形数据。隆起在道路、营地和试炼场边缘逐渐减弱，让原有探索路线与新的山形衔接。坡面的裸岩、路肩、车辙和盐渍随地形与地区变化。[地貌定义](../game/world/coastal_landforms.gd) · [地形生成](../game/world/expedition_terrain.gd)

从灰湾港出发，磨坊周围的谷田和亚麻田、高沼的石墙与石楠、雁尾港的修船滑架与晒网杆、盐场的收盐篮和晾架、岬角的花坡构成不同的工作场所。六区分别使用冰碛杜松、潮间礁池、硫磺岩脉、沙沟花丛、湖岸鸢尾柳丛和蕨类倒木，在步行视距布置前景与坡面。自然覆盖层使用单独的顶点颜料响应，收敛 GL Compatibility 下日照面的亮色。[本岛工作区](../game/world/settled_coast.gd) · [六区地被](../game/world/regional_ground.gd) · [六区步行实景](screenshots/expedition-ground-walk.webp)

高潮实走检查通过本岛全部 15 条道路、六个外岸站点和灯塔观景位。七处沿岸对照使用相同机位、游戏时钟和潮位。可通过 [步行视角复拍脚本](../tools/art/review_worked_coast.gd) 再现右栏。灰湾港的最终风格与昼夜色调留待主创审美验收。

[六区实景对照](screenshots/greybay-regions-godot.webp) · [五时段光照对照](screenshots/graybay-light-cycle.webp) · [标题、HUD 和岛图](screenshots/graybay-interface-godot.webp) · [住宅 Godot 实景](screenshots/coastal-house-godot.webp) · [灰湾港晚霞实景](screenshots/graybay-harbor-godot.webp) · [角色与生物图板](figures/library-cast.webp)

[本岛七处步行机位改造前后](figures/worked-coast-comparison.webp)


### 本岛外岸细节复核

八处沿岸工场从同一版留存工程起测。两栏均为 Godot 4.6.3 GL Compatibility 实机图，机位、61° 视场、潮位、天气和时钟一致。右栏采用合并后的世界，可从西岸同时看见浅滩鱼簖和对岸的新村港。[八处步行视角对照](figures/worked-coast-fivefold.webp)

下表按场地统计本轮可编辑的沿岸手工布景，包括车轮、船肋、水槽、长板和支架。以各机位为圆心，取水平 36 米内、包围盒最长边至少 0.35 米的实体连通件。检查脚本从 Godot 读取两版实际三角网格，按 1 毫米网格焊接顶点后识别连通件。独立地标 GLB、植被、多重网格散布、道路和底层地形均在此口径之外。近远处景物的可见面积和画面品质另以实机图复核。

| 场地 | 上一版部件 | 当前部件 | 倍数 | 从路上可见的工作场所 |
|---|---:|---:|---:|---|
| 风弦磨坊 | 19 | 261 | 13.74 | 带辐条轮的收粮车、条纹秤棚、捆扎麦垛、混种田埂 |
| 松风高地 | 5 | 94 | 18.80 | 草皮羔羊棚、枝编栅栏、剪毛台 |
| 星尺台 | 3 | 51 | 17.00 | 有刻度与铅垂线的子午观测环、星图桌 |
| 白帆盐场 | 47 | 313 | 6.66 | 提卤塔、双轮、重力输卤槽、木筛和盐篮 |
| 雁尾港 | 84 | 557 | 6.63 | 半铺板船肋、双脚吊架、焦油桶、补网台和鱼货箱 |
| 潮钟岬 | 7 | 63 | 9.00 | 分色信号旗、升旗索具、收旗桌和灯油储备 |
| 西岸潮滩 | 5 | 227 | 45.40 | V 形鱼簖、柳条鱼篓、海藻晾架 |
| 岬角驿道 | 1 | 74 | 74.00 | 路旁歇脚棚、驮箱和带花的路肩 |

五段连接路另有果实分筐处、修轮铺、车马水槽、道班桌和泥炭堆，位置沿道路边缘设置。给复拍脚本的输出目录参数后加 `links` 可再现这组机位。[五段连接路对照](figures/worked-coast-links.webp)

工作区按一组一表面合批，视距上限依尺寸设为 66–113 米，混种田埂按床分区，57 米外剔除。在保留上一版其余内容的对照工程中，仅载入本轮沿岸布景。RTX 4060、1000 × 580、八个相同机位的整帧实测增加 6–17 次绘制调用、17,746–48,868 个渲染图元。该差值覆盖本岛沿岸新增内容。村内商铺和六区植被的改动以各自的场景验收为准。

如下命令从两版项目的同一位置导出实体网格，再分别计算部件数。将占位目录改为本机路径，两个项目使用同一个复核脚本。

```text
godot --headless --path OLD_GAME --script ABSOLUTE_REPO/tools/art/inspect_worked_coast.gd -- ABSOLUTE_OLD_OUTPUT
godot --headless --path NEW_GAME --script ABSOLUTE_REPO/tools/art/inspect_worked_coast.gd -- ABSOLUTE_NEW_OUTPUT
python tools/art/measure_worked_coast.py ABSOLUTE_OLD_OUTPUT ABSOLUTE_NEW_OUTPUT
```
