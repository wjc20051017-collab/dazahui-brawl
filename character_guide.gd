extends RefCounted

const Roster := preload("res://character_roster.gd")
const Battle := preload("res://main.gd")
const Ward := preload("res://lantern_ward.gd")
const Appetite := preload("res://jiang_appetite.gd")
const Wking := preload("res://wking_power.gd")
const Axe := preload("res://song_axe.gd")
const Blade := preload("res://wang_blade.gd")
const Magic := preload("res://chen_magic.gd")
const Arsenal := preload("res://hu_arsenal.gd")
const Cao := preload("res://cao_combat.gd")
const DormLeader := preload("res://dorm_leader.gd")


static func role(character_id: StringName) -> String:
	var entry := Roster.entry(character_id)
	if entry.has("moves"):
		return entry.role
	match character_id:
		Roster.LN: return "远程控场"
		Roster.LX: return "灯区支援"
		Roster.JIANG: return "近战坦克"
		Roster.WKING: return "双灵体召唤"
		Roster.SONG: return "成长型重装"
		Roster.WANG: return "高速游击"
		Roster.CHEN: return "冰火法师"
		Roster.HU: return "全能战士"
		Roster.CAO: return "刀枪游击"
		Roster.DORM: return "双剑近战"
		Roster.FANTASY: return "团队支援 · 御驾亲征"
		Roster.REAPER: return "近身突袭 · 死神领域"
		Roster.WILLOW: return "快剑 · 柳域"
		Roster.WU: return "草薙剑 · 火遁"
		Roster.RX: return "赛车旗手"
		Roster.ATIEN: return "森林召唤师"
		Roster.LIUJING: return "控场 · 心流剑士"
	return ""


static func skills(character_id: StringName) -> Array:
	var entry := Roster.entry(character_id)
	if entry.has("moves"):
		var result := []
		for move in entry.moves:
			result.append([move.name, "冷却 %s 秒" % str(move.cooldown), move.description])
		return result
	match character_id:
		Roster.ATIEN:
			return [
				["老鼠与史莱姆", "老鼠 2 / 红 5 / 蓝绿 2", "短按放老鼠，长按轮流放出三色史莱姆。蓝减速，绿每秒毒伤 1 点、持续 5 秒，可叠加。"],
				["森林", "每秒恢复 5% / 15 秒冷却", "随机种下四棵各有自身 10% 最大生命的树。范围内友军和召唤物回血。"],
				["召唤", "三选一 / 10 秒冷却", "石人重拳 11 点，火人持续喷火，冰人自爆扣 10% 最大生命、冰冻 2 秒。"],
				["圣龙使者", "天火 2 点/秒 × 15 秒", "再按大招召回。F 上下龙（本地红方用小键盘 4）。骑乘合并血量，普攻为追踪爆裂火球，龙死后冷却 20 秒。"],
			]
		Roster.RX:
			return [
				["长柄赛车旗", "气浪 9 / 撞击 12", "短按发必中穿墙声波。长按加速 50%，撞退一个身位后可追撞。装甲激光也必中。"],
				["末代转子", "16 点 / 冷却 10 秒", "插旗召唤穿墙赛车。接奖杯时八向齐撞再补四辆，每辆 4 点，压制 5 秒。"],
				["世界冠军", "冷却 10 秒", "奖杯压住目标 1.4 秒。接普攻闪现，八向残影连旗，伤害 3 / 4 / 5，压制 3 秒。"],
				["汽车人变身！", "全场 20% 最大生命", "每回合一次。装甲常驻，移速 +30%。短按激光 8 点，长按无限蓄力，光束持续追踪。"],
			]
		Roster.WU:
			return [
				["草薙剑四段", "6 / 6 / 8 / 7", "斩、斩、刺，第四段派出可被击倒的分身。分身砍中一次就消失。"],
				["豪火球", "冷却 7 秒", "走动时长按蓄力，松手发射。蓄力无上限，越久越大、越痛，锁定后命中才爆炸。"],
				["雷剑附魔 · 天照", "冷却 10 秒", "5 秒内普攻 +2，命中眩晕 0.5 秒。黑火灼烧 7 秒，每秒 1 点。"],
				["大胖小子冲击", "冷却 15 秒", "五个分身依次锁定坠击，每次扣 6% 最大生命。落地分身 30% 血，普攻 1%。"],
			]
		Roster.WILLOW:
			return [
				["细剑刺击", "5 点 / 两身位", "沿面朝方向疾刺两身位。合一后点按飞剑，长按持续积攒护剑，松手后再点齐发。"],
				["柳叶", "冷却 5 秒", "左上角种柳，领域内敌人减速 20%。从第 2 次起，恢复最多同等人数队友 20% 最大生命。"],
				["惊心", "3 点 × 5", "五连刺期间无敌。每刺叠一层惊心，满 10 层刷新此技能。基础冷却 5 秒。"],
				["我心为柳", "每回合一次", "回柳树下，回满血与惊心值，刷新 U、I，前 2 秒无敌。飞剑、护剑持续到回合结束。"],
			]
		Roster.REAPER:
			return [
				["黑色太刀", "6 / 7 / 9 点", "依次斩击、直刺、大斩。化烟后覆盖变宽，死神形态下刀光转红。"],
				["化烟", "冷却 10 秒", "化成黑烟瞬移到敌人身后。接下来 1 秒内，所有攻击伤害翻倍，太刀攻击距离增加 50%。"],
				["偷鸡", "15% 最大生命", "穿过建筑瞬移到敌人面前，连续三次锁定斩击，结算后回原位。冷却 10 秒。"],
				["死神", "每回合一次", "前 5 秒无敌，每秒回 8% 最大生命，死神常驻。\n攻速与伤害 +15%，4 身位内敌人减速 50%。"],
			]
		Roster.LIUJING:
			return [
				["蓝色虚拟剑", "短按 / 长按", "短按劈砍 7 点。长按无视距离和建筑，飞剑到敌人身边，每秒斩击 9 点，松手收剑。"],
				["召唤女柳惊", "冷却 10 秒", "全场最多同时存在 10 个，各有 10 点生命。召唤时本体回 15% 最大生命。\n每 3 秒发慢速追踪球，造成 2% 最大生命伤害并减速 50%，持续 2 秒。"],
				["像素连招", "冷却 10 秒", "把双方拉进独立领域，拳套、四向剑阵、像素雷分段命中，5 秒共扣 15% 最大生命。结束时返回原位。"],
				["像素虚拟空间", "每局一次", "战场变为蓝色数码空间，心流持续到本局结束。飞行、移速与攻速 +50%，双剑释放必中剑气，命中回 3% 最大生命。"],
			]
		Roster.FANTASY:
			return [
				["赤曜法球 / 御剑", "法球治疗", "红球穿过建筑锁定队友，优先治疗受伤队友，回复 5% 最大生命。\n御驾亲征后短按挥剑，长按释放蓄力剑气。"],
				["皇之血域", "冷却 10 秒", "全队 10 秒内移速与攻速 +20%、护盾 20% 最大生命。\n柳晞的护盾虚影随护盾消散。"],
				["皇之恩赐", "持续 10 秒", "金色领域直径 15 个身位。圈内队友每秒回复 10% 最大生命。\n柳念现身，臣少飞行穿墙。K 可横跨战场，冷却 5 秒。"],
				["王之裁决", "每局一次", "全体敌人扣 20% 最大生命，地图永久变红。\n蓄力无上限，越久越宽、越远、越痛。命中自疗 5%。"],
			]
		Roster.LN:
			return [
				["光球", "%d 点" % Battle.INK_DAMAGE, "%d 像素内自动追踪，命中叠 1 层印记。" % Battle.LN_LOCK_RANGE],
				["迟到", "%d 层印记" % Battle.LN_SKILL_COSTS[0], "敌人移速降低 %d%%，持续 %.1f 秒。\n训练营对友方假人使用时改为加速。" % [Battle.LN_TEMPO_CHANGE * 100, Battle.LN_TEMPO_SECONDS]],
				["划名", "%d 层印记" % Battle.LN_SKILL_COSTS[1], "给目标挂上划名标记，作为合册的前置条件。"],
				["合册", "%d 层印记" % Battle.LN_SKILL_COSTS[2], "消耗划名，扣目标 %d%% 最大生命。\n训练营对友方假人使用时改为等量治疗。" % (Battle.LN_FOLD_FRACTION * 100)],
			]
		Roster.LX:
			return [
				["月牙光波", "%d 点" % Battle.LX_ATTACK_DAMAGE, "朝面对方向发射并击退敌人。\n站在自己的灯区出手，击退距离增加 50%。"],
				["点灯", "冷却 %d 秒" % Ward.COOLDOWNS[0], "灯区持续 %d 秒，每秒回 %.1f 点，受到伤害减少 %d%%。" % [Ward.LIGHT_SECONDS, Ward.HEAL_PER_SECOND, (1.0 - Ward.DAMAGE_SCALE) * 100 + 0.001]],
				["提灯行", "冷却 %d 秒" % Ward.COOLDOWNS[1], "向前突进，点亮的灯随身移动，剩余亮灯时间照常消耗。"],
				["熄灯", "冷却 %d 秒" % Ward.COOLDOWNS[2], "熄灭已点亮的灯，眩晕灯旁敌人 %.2f 秒。\n不额外造成伤害。" % Ward.STUN_SECONDS],
			]
		Roster.JIANG:
			return [
				["撞击 / 翻滚", "点按 / 长按", "点按撞击 %d 点；长按翻滚，单撞扣目标最大生命 %d%%。\n大肉形态重拳 %d%%，滚动流星锤 %d%%，均按目标最大生命。" % [Appetite.BUMP_DAMAGE, Appetite.ROLL_HIT_FRACTION * 100, Appetite.ARMOR_HIT * 100, Appetite.METEOR_HIT * 100]],
				["暴食", "结束后冷却 %d 秒" % Appetite.FEAST_COOLDOWN, "持续 %d 秒，体型 +20%%，结束回复 %d%% 最大生命。\n翻滚时吃下，体型叠到 +40%%，额外加速 15%%，撞击 +%d 点。" % [Appetite.FEAST_SECONDS, Appetite.FEAST_HEAL * 100, Appetite.FED_ROLL_DAMAGE]],
				["盛宴", "冷却 %d 秒" % Appetite.FOOD_COOLDOWN, "随机落地一份食物，停留 %d 秒，双方拾取均触发暴食。" % Battle.FOOD_SECONDS],
				["大肉", "每局一次", "立即回复 %d%% 最大生命，获得 10%% 减伤。\n换上黑铠甲并维持到本局结束。" % (Appetite.ARMOR_HEAL * 100)],
			]
		Roster.WKING:
			return [
				["光球 / 铅笔", "长按锁定", "光球 %d 点，铅笔 %d 点。两种普攻均锁定目标、穿过掩体，命中后击退。铅笔命中留印记。" % [Wking.ORB_DAMAGE, Wking.PENCIL_DAMAGE]],
				["借灯 / 橡皮", "借灯冷却 %d 秒" % Wking.LAMP_COOLDOWN, "借灯 %d 秒，每秒回复 2%% 最大生命，熄灯晕敌 1 秒。\n二阶段橡皮消耗铅笔印记，扣目标 1/3 最大生命。" % Wking.LAMP_DURATION],
				["唤念", "冷却 %d 秒" % Wking.CALL_COOLDOWN, "灵体行动 5 / 10 / 15 次循环。半血及以下每次自疗 1%；\n高于半血每次打 2 点，附带移速、印记与收尾效果。",
					"第一轮改变移速，第二轮大印记结算 10% 最大生命，第三轮额外结算 20%。低血时回复自己，高血时伤害对方。复活后改为双灵体自动行动。"],
				["擦除", "每局一次", "主动无视血量斩杀。若未使用就阵亡，原地满血复活。\nK 向前瞬移两个身位，P 随机释放其他角色大招。"],
			]
		Roster.SONG:
			return [
				["巨斧", "%d + %d 点" % [Axe.SWEEP_DAMAGE, Axe.CHOP_DAMAGE], "按一次先横砍、再竖劈。每套挥砍让斧头成长一次，\n挥空也成长，本局攻击范围无上限。"],
				["身外身", "冷却 %d 秒" % Axe.CLONE_COOLDOWN, "最多两个永久分身，各有本体 1/3 生命和伤害。\n分身自动攻击、独立养斧，跟放飞斧和大招。"],
				["飞斧", "冷却 %d 秒" % Axe.THROW_COOLDOWN, "基础 %d 点，每挥斧 3 次再加 1 点。\n大小与伤害在出手时确定，追踪直到命中。" % Axe.THROW_DAMAGE],
				["乐乐操作", "冷却 %d 秒" % Axe.ULTIMATE_COOLDOWN, "失控旋转 %d 秒，单次 %d 点，期间可被打。\n从发动满 %d 秒随机倒地、呕吐或爬行。" % [Axe.SPIN_SECONDS, Axe.SPIN_DAMAGE, Axe.ULTIMATE_COOLDOWN]],
			]
		Roster.WANG:
			return [
				["太刀", "%d 点" % Blade.DAMAGE, "移动中可出刀，横斩范围 %d 像素，突刺范围 %d 像素。" % [Blade.REACH, Blade.REACH + 5.0]],
				["加速与强化斩", "失败冷却 %d 秒" % Blade.RUSH_COOLDOWN, "移速 +30%%，持续 %d 秒。下一刀范围 +50%%、伤害 +30%%。\n命中且加速期间未挨打，技能立即刷新。" % Blade.RUSH_SECONDS],
				["空间脚", "冷却 %d 秒" % Blade.KICK_COOLDOWN, "从对手背后传送出脚，必中 %d 点，减速 20%% 持续 %d 秒。" % [Blade.KICK_DAMAGE, Blade.KICK_SLOW_SECONDS]],
				["群影踢", "散尽后冷却 %d 秒" % Blade.CLONE_COOLDOWN, "十个分身反复踢。各自首脚扣目标 %d%% 最大生命。\n后续只有控制，倒地期间仍会受伤。" % roundi(Blade.CLONE_DAMAGE * 100.0),
					"每个分身约每 0.8 秒可踢一次。概率控制包括减速或眩晕 2 秒，以及倒地 5 秒。"],
			]
		Roster.CHEN:
			return [
				["火球 / 冰锥", "点按 / 长按", "点按火球 %d 点，第五次命中爆炸加 %d 点。\n长按冰锥 %d 点，减速 5%%；两种弹道均轻微追踪。" % [Magic.FIRE_DAMAGE, Magic.BURST_DAMAGE, Magic.ICE_DAMAGE],
					"火球爆炸发生在第五次命中的目标身上。冰锥减速持续 2 秒，同时生效的减速只取最高档。"],
				["强化", "结束后冷却 %d 秒" % Magic.BOOST_COOLDOWN, "戴帽并强化 %d 秒。火球加大、伤害 %d 点，冰锥减速 8%%。\n与巨大化叠加后穿墙火球伤害 %d 点。" % [Magic.BOOST_SECONDS, Magic.BOOSTED_FIRE_DAMAGE, Magic.STACKED_FIRE_DAMAGE]],
				["飞行", "冷却 %d 秒" % Magic.FLIGHT_COOLDOWN, "飞行 %d 秒，移速 +10%%，无视地形并可继续普攻。" % Magic.FLIGHT_SECONDS],
				["变身", "结束后冷却 %d 秒" % Magic.GIANT_COOLDOWN, "体型 ×3 持续 %d 秒，火球穿墙 %d 点，冰柱 %d 点并冻结 2 秒。\n50%% 概率摔倒 5 秒，倒地期间仍能被打。" % [Magic.GIANT_SECONDS, Magic.GIANT_FIRE_DAMAGE, Magic.PILLAR_DAMAGE]],
			]
		Roster.HU:
			return [
				["武器普攻", "基础伤害", "剑 %d、刀 %d、弓 %d、匕首 %d 点。\n剑均衡，刀范围大，弓远射，匕首出手快。" % Arsenal.DAMAGE],
				["全能专家", "冷却 %d 秒" % Arsenal.SWAP_COOLDOWN, "剑 → 刀 → 弓 → 匕首，按一次换一把。\n专精期间锁定当前武器。"],
				["专精", "结束后冷却 %d 秒" % Arsenal.FOCUS_COOLDOWN, "持续 %d 秒。双剑伤害和攻速翻倍；巨刀更远更重但慢。\n弩箭穿墙必中晕 %d 秒；匕首攻速翻倍、移速 +20%%。" % [Arsenal.FOCUS_SECONDS, Arsenal.BOLT_STUN],
					"强化巨刀 14 点，弩箭 3 点。弓在开专精时立即射出一发弩箭。"],
				["借招", "每局 %d 次" % Arsenal.BORROW_COUNT, "开局即可复制对手大招，连用无需等原招冷却。\n对手保留大招。WKING 与胡涛镜像不可偷。",
					"复制大肉或变身后，普攻随大招形态变化。训练营按 T 切换用于练习的借招对象。"],
			]
		Roster.CAO:
			return [
				["连斩", "%d + %d 点" % Cao.SLASH_DAMAGE, "第一刀结束后再次点按接第二刀，附带 %d 点追踪剑气。\n剑气遇障消失，长按不会接段。" % Cao.WAVE_DAMAGE],
				["残影强斩", "冷却 %d 秒" % Cao.ECHO_COOLDOWN, "%d 秒内普攻范围 +35%%、伤害 ×1.5。再按瞬间隔墙返回，\n回复残影期间实际损失生命的 50%%。" % Cao.ECHO_SECONDS],
				["冲锋枪", "冷却 %d 秒" % Cao.GUN_COOLDOWN, "持续 %d 秒，每秒约 %.0f 发，每发 %d 点。\n子弹不转向，移动撞墙时可翻越，能与残影共存。" % [Cao.GUN_SECONDS, 1.0 / Cao.GUN_INTERVAL, Cao.BULLET_DAMAGE]],
				["分身 / 旋转光球", "冷却 %d 秒" % Cao.ULT_COOLDOWN, "每次施放随机：15 个小分身各有本体 15%% 生命，每击 1 点。\n或 3 颗光球，每次碰撞 %d 点并回自身 3%% 生命。" % Cao.ORBIT_DAMAGE],
			]
		Roster.DORM:
			return [
				["挥剑 · 越打越大", "%d / %d 点" % [DormLeader.BASE_DAMAGE, DormLeader.DUAL_DAMAGE], "平时单剑，贪食改双剑。每受击一次外观 +5%。\n体型变化不改变碰撞和攻击范围。",
					"每次有效命中使外观增加原始大小的 5%。贪食在累积后的体型上再乘 2。"],
				["贪食", "结束后冷却 %d 秒" % DormLeader.SKILL_COOLDOWN, "持续 %d 秒，体型 ×2，卸下背剑改双持。\n获得自身最大生命 10%% 的护盾。" % DormLeader.SKILL_SECONDS],
				["暴怒", "结束后冷却 %d 秒" % DormLeader.SKILL_COOLDOWN, "持续 %d 秒，领域半径 %d 像素，每秒 %d 点。\n移速和攻速 +20%%，可与贪食叠加。" % [DormLeader.SKILL_SECONDS, DormLeader.RAGE_RADIUS, DormLeader.RAGE_DPS]],
				["法天象地", "一局一次", "一、二技能各用一次解锁。红影砸落扣敌最大生命 20%。\n影随至局末，攻击距离、攻速、免伤 +10%，命中吸血 5%。",
					"落地伤害按敌方最大生命计算。后续每次有效伤害回复自身最大生命 5%。"],
			]
	return []
