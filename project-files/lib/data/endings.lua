-- lib/data/endings.lua
-- 结局：rank 1 最上，5 最下；scene 取屏幕白名单。
-- 含盛世/中兴/守成/偏安/暴亡/亡国/禅让/被废/寿终正寝九种。
-- cond 为触发阈值表：键取 stats(wang/min/jun/wei/cai/de)、res(gold/grain/troops/pop/corr/tech)
-- 及 health/age/year；裸键为「≥阈值」，带 _max 后缀为「≤阈值」。
-- prio 越小越先判定；恶终优先于善终，善终内部由高到低。
-- 全部不命中时，game.lua 的 check_end 只对必死之局（健康/民心/军心归零、年逾七十）兜底。

return {
  { id = "shengshi", name = "盛世", rank = 1, prio = 2, scene = "s_prosper",
    cond = { year = 9, min = 90, wei = 90, tech = 60, health = 50 },
    text = "御宇三十年，仓廪充溢，刑措不用。四夷遣使入贡，道不拾遗。史臣书曰：三代以下，未之有也。" },

  { id = "zhongxing", name = "中兴", rank = 2, prio = 3, scene = "s_prosper",
    cond = { year = 8, min = 75, wei = 75, tech = 50, health = 50 },
    text = "承大乱之后，厉精图治。十年之间，府库复实，边防复固。海内称之曰中兴之主。" },

  { id = "chanzang", name = "禅让", rank = 2, prio = 4, scene = "s_court",
    cond = { year = 10, de = 85, min = 60, health_max = 50 },
    text = "以天命有归，下诏禅位。从容出宫，居于别馆。史臣谓其知进退，不失为令主。" },

  { id = "shoucheng", name = "守成", rank = 3, prio = 5, scene = "s_court",
    cond = { year = 8, min = 50, health = 40 },
    text = "谨守祖宗成法，不轻改作。在位既久，国无大患，亦无大功。后世谓之守成之主。" },

  { id = "shouzhong", name = "寿终正寝", rank = 3, prio = 6, scene = "s_court",
    cond = { age = 70 },
    text = "享国既久，寿逾古稀。一日不豫，崩于正寝。遗诏薄葬，百姓思之。" },

  { id = "pianan", name = "偏安", rank = 4, prio = 7, scene = "s_court",
    cond = { year = 8, wang_max = 45, min = 20 },
    text = "疆土日蹙，仅保一隅。虽无亡国之祸，然威令不出都门，史臣惜之。" },

  { id = "baowang", name = "暴亡", rank = 5, prio = 1, scene = "s_collapse",
    cond = { health_max = 0, age_max = 69 },
    text = "春秋方盛，忽崩于寝殿。或言丹药，或言内变。储位未定，人心惶惶。" },

  { id = "wangguo", name = "亡国", rank = 5, prio = 1, scene = "s_collapse",
    cond = { min_max = 0 },
    text = "兵临城下，宗庙不守。帝自去冠冕，素车出降。社稷遂绝，海内易主。" },

  { id = "beifei", name = "被废", rank = 5, prio = 1, scene = "s_collapse",
    cond = { jun_max = 0 },
    text = "权臣矫诏，太后下废立之命。幽居别宫，不复预闻国政。春秋祭祀亦不及焉。" },
}
