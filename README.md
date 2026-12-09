# 大杂烩乱斗 · 角色工坊

用一张二次元参考图和一段技能描述制作角色，再把它加入《大杂烩乱斗》的选角名单。当前原型用 Codex 理解口述并生成美术，导入工具把配置和素材编成游戏资源。

## 运行示例

1. 用 Godot 4.7.2 导入项目根目录的 project.godot。
2. 运行游戏，进入训练营。在角色栏右端选择「风行（工坊示例）」。
3. 使用 WASD 移动。J 发出追踪风刃，U 冲刺，I 回血并获得护盾，O 延迟释放减速范围打击。

![实例角色选角画面](docs/workshop-select.png)

## 制作新角色

[角色工坊使用说明](角色工坊.md)包含技能配置、图集和导入步骤。[示例配置](workshop/sample-spec.json)展示了一次按键如何组合几个动作。当前可用的模块有追踪或直射弹体、近战斩击、冲刺、范围打击、治疗、护盾和减速。

配置和角色资源由导入工具写入 workshop/characters，选角目录由 workshop/catalog.gd 生成。示例角色可在训练营、人机和本地对战使用。选择局域网对战时会使用正式角色名单。

## 验证与导出

仓库包含 Windows 导出预设。安装与编辑器相同版本的 Godot Windows 导出模板后，可在项目菜单导出。

用 Godot 命令行运行已导入的工程，可以重复检查选角、伤害、护盾、冷却和本地对战。

    godot --headless --path . --editor --import --quit
    godot --headless --path . --fixed-fps 60 --script res://tests/workshop_playable_verify.gd

第三方素材来源和授权记录位于 [art/SOURCES.txt](art/SOURCES.txt)。
