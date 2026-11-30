# Blender 源资产

项目根目录中的 `art_source/environment` 保存可编辑的 Blender 源文件，`game/assets/environment` 保存引擎导入的 GLB 和共享材质。两个目录使用相同的分类和资产 ID。例如，`architecture/houses/ENV_House_Coastal_01.blend` 对应同分类下的同名 GLB。在 Blender 的 Scene 自定义属性中可找到 `asset_id` 和 `definition`。

## 重建与再导出

以下命令在仓库根目录运行。将 `blender` 换成 Blender 4.5 LTS 可执行文件的路径。构建会更新指定资产的源文件和导出文件。

```sh
blender -b --python-exit-code 1 -P art_source/environment/scripts/build.py -- --list
blender -b --python-exit-code 1 -P art_source/environment/scripts/build.py -- ENV_House_Coastal_01
```

在 Blender 中手工调整源文件后，使用以下命令保留调整并重新导出。参数 `--all` 可按注册表重建整库。`--materials` 单独刷新公共材质。构建成功后终端输出尺寸包围盒、三角面数、表面数、材质名及 GLB 字节数。

```sh
blender -b --python-exit-code 1 -P art_source/environment/scripts/build.py -- --export-only ENV_House_Coastal_01
```

## 源文件组织

- `scripts/ENV_House_Coastal_01.py` 是首栋住宅的独立定义。`scripts/architecture_mesh.py` 负责表面、截面、边缘、UV 和分组拼装。
- 在 `scripts/ENV_*.py` 中定义 `CATEGORY` 和无参数 `build()` 可注册单个资产。建筑分类例如 `architecture/houses`，植物可用 `nature/coastal_plants`，木桶可用 `props/containers`。目录会随首个资产的构建创建。
- 一组共享设计的模型可使用 `scripts/definitions/<family>.py`，定义 `ASSETS = {资产ID: 分类路径}` 和 `build(asset_id)`。每次建模从独立的空场景开始。角色定义使用 `cast/islanders`、`cast/wildlife` 分类，源文件和导出文件进入与环境库并列的 `cast` 目录。
- `scripts/palette.py` 定义 sRGB 色样、粗糙度、金属度和画笔底纹。用 `material("MAT_Wood_Teal")` 给网格赋色，底纹会嵌入 Blender 和 GLB。Godot 使用导入设置关联同名公共 `.tres`。修改共享色板后，重建使用该材质的模型，同时更新源文件与 GLB。
- 默认 Blender 以米为单位、Z 向上。建筑街道面朝 −Y，Godot 场景中对应 +Z。源原点放在接地点或资产的功能枢轴。运动部件保留具名节点和局部枢轴。住宅的原点在墙体中心投影的地面，门廊向前伸出。
- 画笔 UV 使用 `TEXCOORD_0`，顶点颜料使用活动颜色层导出至 `COLOR_0`。对有底纹但缺少 UV 的网格，导出流程依据面法线做平面投影。纹理方向重要的资产应在定义或源文件中设计 UV。

Godot 导入和预览见仓库的 [环境资产生产管线](../../docs/ENVIRONMENT_ASSET_PIPELINE.md)，资产状态见[环境资产清单](../../game/assets/environment/ASSET_CATALOG.md)。
