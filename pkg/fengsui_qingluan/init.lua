local extension = Package:new("fengsui_qingluan")
extension.extensionName = "fengsui"
extension.game_modes_whitelist = { "new_heg_mode", "fengsui_heg__mode" }

-- 当前子包武将注册顺序
local hulie = General:new(extension, "fengsui_heg__hulie", "jin", 4)
hulie:addSkills { "fengsui_heg__kunshi", "fengsui_heg__fudao" }

local zuti = General:new(extension, "fengsui_heg__zuti", "jin", 4)
zuti:addSkills { "fengsui_heg__kangying", "fengsui_heg__jietu" }

local fengsui_heg__wangrong = General:new(extension, "fengsui_heg__wangrong", "jin", 3)
fengsui_heg__wangrong:addCompanions("fengsui_heg__shantao")
fengsui_heg__wangrong:addCompanions("fengsui_heg__hejiao")
fengsui_heg__wangrong:addSkill("fengsui_heg__fumiao")
fengsui_heg__wangrong:addSkill("fengsui_heg__ruwu")

local fengsui_heg__xiejiu = General:new(extension, "fengsui_heg__xiejiu", "jin", 3)
fengsui_heg__xiejiu.gender = General.Female
fengsui_heg__xiejiu:addSkill("fengsui_heg__yuchen")
fengsui_heg__xiejiu:addSkill("fengsui_heg__guitu")

local wangqian = General:new(extension, "fengsui_heg__wangqian", "jin", 3, 3, General.Female)
wangqian:addSkills { "fengsui_heg__yaxi", "fengsui_heg__xiarong" }

local lemin = General:new(extension, "fengsui_heg__lemin", "jin", 3, 3, General.Female)
lemin:addSkills { "fengsui_heg__juanyi", "fengsui_heg__lishi" }

local shanxia = General:new(extension, "fengsui_heg__shanxia", "jin", 4)
shanxia:addSkills { "fengsui_heg__kuohu", "fengsui_heg__qiongbu" }

local songyi = General:new(extension, "fengsui_heg__songyi", "jin", 3)
songyi:addSkills { "fengsui_heg__qinghuang", "fengsui_heg__pinliu" }

local jin_yueguang = General:new(extension, "fengsui_heg__jinsister", "jin", 3, 3, General.Female)
jin_yueguang:addSkills { "fengsui_heg__yaomingmain", "fengsui_heg__yaomingdeputy", "fengsui_heg__chuguang" }

local biyu = General:new(extension, "fengsui_heg__biyu", "jin", 3, 3, General.Female)
biyu:addSkills { "fengsui_heg__qusheng", "fengsui_heg__jinshi" }

local xixuan = General:new(extension, "fengsui_heg__xixuan", "jin", 3, 3, General.Female)
xixuan:addSkills { "fengsui_heg__nizi", "fengsui_heg__buge" }

local wangxizhi = General:new(extension, "fengsui_heg__wangxizhi", "jin", 3)
wangxizhi:addSkills { "fengsui_heg__fuyang", "fengsui_heg__zhuiji", "fengsui_heg__tishi" }

local wenqiao = General:new(extension, "fengsui_heg__wenqiao", "jin", 4)
wenqiao:addSkills { "fengsui_heg__shangmu", "fengsui_heg__dunmeng" }

local hejiao = General:new(extension, "fengsui_heg__hejiao", "jin", 3)
hejiao:addSkills { "fengsui_heg__jiezhi", "fengsui_heg__qingsong" }

local simayou = General:new(extension, "fengsui_heg__simayou", "jin", 3)
simayou:addSkills { "fengsui_heg__zhenchao", "fengsui_heg__jude" }
simayou:addCompanions("fengsui_heg__jiabao")

local hanmi = General:new(extension, "fengsui_heg__hanmi", "jin", 4)
hanmi.mainMaxHpAdjustedValue = -1
hanmi:addCompanions("fengsui_heg__jiawu")
hanmi:addCompanions("fengsui_heg__hanshou")
hanmi:addSkills { "fengsui_heg__chengtiao", "fengsui_heg__juesi", "fengsui_heg__menyin" }

local jiami = General:new(extension, "fengsui_heg__jiami", "jin", 3)
-- 贾谧是韩谧的变更武将，必须能被 changeHero 正常加载；不作为隐藏武将注册。
jiami.hidden = true
jiami:addCompanions("fengsui_heg__panan")
jiami:addCompanions("fengsui_heg__lujii")
jiami:addSkills { "fengsui_heg__yanyu", "fengsui_heg__duanyuan" }

local zuosi = General:new(extension, "fengsui_heg__zuosizuofen", "jin", 3, 3, General.Bigender)
zuosi:addSkills { "fengsui_heg__yandu", "fengsui_heg__chongjing", "fengsui_heg__aishan" }

local zhugelian = General:new(extension, "fengsui_heg__zhugelian", "jin", 3, 3, General.Female)
zhugelian:addSkills { "fengsui_heg__chaohua", "fengsui_heg__qiju" }

local peixia = General:new(extension, "fengsui_heg__peixia", "jin", 3)
peixia:addSkills { "fengsui_heg__xuanke", "fengsui_heg__huishang" }

local lianglvzhu = General:new(extension, "fengsui_heg__lianglvzhu", "jin", 3, 3, General.Female)
lianglvzhu:addSkills { "fengsui_heg__yuzhui", "fengsui_heg__wangmeng" }
lianglvzhu:addCompanions("fengsui_heg__shichong")
lianglvzhu:addCompanions("fengsui_heg__songyi")

local shichong = General:new(extension, "fengsui_heg__shichong", "jin", 4)
shichong:addSkills { "fengsui_heg__jihu" }
shichong:addCompanions("fengsui_heg__lianglvzhu")
shichong:addCompanions("fengsui_heg__jiami")

wangqian:addCompanions("fengsui_heg__weijie")
lemin:addCompanions("heg__simaying")
biyu:addCompanions("heg__simaliang")
xixuan:addCompanions("fengsui_heg__wangxizhi")
wangxizhi:addCompanions("fengsui_heg__xixuan")
zhugelian:addCompanions("heg__simazhou")


local jiawu = General:new(extension, "fengsui_heg__jiawu", "jin", 3, 3, General.Female)
jiawu:addCompanions( "fengsui_heg__hanshou")
jiawu:addSkills { "fengsui_heg__huaixiang", "fengsui_heg__liusu" }

local hanshou = General(extension, "fengsui_heg__hanshou", "jin", 3)
hanshou:addCompanions("fengsui_heg__jiawu")
hanshou:addSkills { "fengsui_heg__yuyuan", "fengsui_heg__ruxiang" }

assert(#extension.generals == 24, "fengsui_qingluan must register exactly 24 generals")


Fk:loadTranslationTable{
  ["fengsui_heg__jiawu"] = "贾午",
  ["#fengsui_heg__jiawu"] = "情梦归尘",
  ["designer:fengsui_heg__jiawu"] = "官方",
  ["illustrator:fengsui_heg__jiawu"] = "官方",
  ["cv:fengsui_heg__jiawu"] = "官方",
  ["fengsui_heg__huaixiang"] = "怀香",
  [":fengsui_heg__huaixiang"] = "同势力角色的回合内每种类别限一次，当有牌不因使用或打出而进入弃牌堆后，你可以令一名确定势力的其他角色本回合视为未确定势力并获得其中一张。",
  ["fengsui_heg__huaixiangRemake3"] = "怀香",
  [":fengsui_heg__huaixiangRemake3"] = "同势力角色的回合内每种类别限一次，当有牌不因使用或打出而进入弃牌堆后，你可以令一名确定势力的角色本回合视为未确定势力并获得其中一张。",
  ["#fengsui_heg__huaixiang-card"] = "怀香：选择一张本次进入弃牌堆且本回合未获得过类别的牌",
  ["#fengsui_heg__huaixiang-target"] = "怀香：令一名其他确定势力的角色本回合视为未确定势力",
  ["#fengsui_heg__huaixiangRemake3-card"] = "怀香：选择一张本次进入弃牌堆且本回合未获得过类别的牌",
  ["#fengsui_heg__huaixiangRemake3-target"] = "怀香：令一名确定势力的角色本回合视为未确定势力",
  ["@fengsui_heg__huaixiang-turn"] = "怀香",
  ["@fengsui_heg__huaixiang_category-turn"] = "怀香",
  ["fengsui_heg__huaixiangRemake"] = "怀香",
  [":fengsui_heg__huaixiangRemake"] = "出牌阶段，你可以重铸一张本回合未进入弃牌堆类别的牌并选择一名已确定势力的角色，其本回合视为未确定势力。",
  ["fengsui_heg__liusu"] = "流愫",
  [":fengsui_heg__liusu"] = "出牌阶段限一次，你可以重铸一张牌，若此牌合法目标中包含任意名未确定势力角色或同势力角色，回合结束后你可以令至多等量名角色将手牌摸至体力上限。",
  ["fengsui_heg__liusuRemake2"] = "流愫",
  [":fengsui_heg__liusuRemake2"] = "出牌阶段限一次，你可以重铸一张牌，若此牌合法目标中包含任意名未确定势力角色，回合结束后你可以令至多等量名角色将手牌摸至体力上限。",
  ["#fengsui_heg__liusu"] = "流愫：重铸一张牌，并记录其合法目标中的未确定势力或同势力角色数",
  ["#fengsui_heg__liusuRemake2"] = "流愫：重铸一张牌，并记录其合法目标中的未确定势力角色数",
  ["#fengsui_heg__liusuRemake2-fill"] = "流愫：选择至多 %arg 名角色将手牌摸至体力上限",
  ["@fengsui_heg__liusu_unknown-turn"] = "流愫",
  ["#fengsui_heg__liusu-fill"] = "流愫：选择至多 %arg 名角色将手牌摸至体力上限",
  ["fengsui_heg__liusuRemake"] = "流愫",
  [":fengsui_heg__liusuRemake"] = "出牌阶段限一次，你可以弃置一张牌并获得弃牌堆第一张与此牌合法目标数相同的非同名基本牌或普通锦囊牌。若其合法目标中包含任意名未确定势力角色，回合结束后你可以令等量名角色将手牌摸至体力上限。",
  ["#fengsui_heg__liusuRemake"] = "流愫：弃置一张牌并从弃牌堆中检索一张合法目标数相同的其他牌",
  ["#fengsui_heg__liusuRemake-fill"] = "流愫：选择至多 %arg 名角色将手牌摸至体力上限",
  ["$fengsui_heg__huaixiang1"] = "此乃西域奇香，特为君留，望君珍重。",
  ["$fengsui_heg__huaixiang2"] = "窃此御赐之物，只为赠予意中人。",
  ["$fengsui_heg__huaixiang3"] = "香为信，君可解我意？",
  ["$fengsui_heg__huaixiang4"] = "愿此香，如我常伴君侧，须臾不离。",
  ["$fengsui_heg__liusu1"] = "夜已深，不知韩郎……今宵来否？",
  ["$fengsui_heg__liusu2"] = "情之所至，岂是礼法能拘？我意已决！",
  ["$fengsui_heg__liusu3"] = "一念起，万水千山；一念定，不计后果。",
  ["$fengsui_heg__liusu4"] = "世间情爱，本就无迹可寻，亦无墙可挡。",
  ["~fengsui_heg__jiawu"] = "此生得一知己...纵使情深不寿...亦无悔也......",
}

Fk:loadTranslationTable{
  ["fengsui_heg__hanshou"] = "韩寿",
  ["#fengsui_heg__hanshou"] = "窃香郎",
  ["designer:fengsui_heg__hanshou"] = "官方",
  ["illustrator:fengsui_heg__hanshou"] = "官方",
  ["cv:fengsui_heg__hanshou"] = "官方",
  ["fengsui_heg__yuyuan"] = "逾垣",
  [":fengsui_heg__yuyuan"] = "你于每回合使用的首张单体基本牌或普通锦囊牌可以额外指定任意名未确定势力角色为目标（无距离限制），若其中没有角色受到伤害且你的武将牌均明置，你暗置此武将牌。",
  ["#fengsui_heg__yuyuan-extra"] = "逾垣：额外指定未确定势力角色为目标",
  ["fengsui_heg__ruxiang"] = "濡香",
  [":fengsui_heg__ruxiang"] = "当你明置此武将牌时，你可以使用一张牌（不计入次数）；当你受到或造成伤害后，你可以重铸至多等同于此伤害值张牌。",
  ["#fengsui_heg__ruxiang-use"] = "濡香：你可以使用一张牌（不计入次数）",
  ["#fengsui_heg__ruxiang-recast"] = "濡香：你可以重铸至多%arg张牌",
  ["$fengsui_heg__yuyuan1"] = "高墙虽险，难阻此心向卿。",
  ["$fengsui_heg__yuyuan2"] = "嘘……莫要惊动了巡夜之人。",
  ["$fengsui_heg__yuyuan3"] = "贾公面前，还需……多加收敛。",
  ["$fengsui_heg__yuyuan4"] = "墙内有佳人，区区垣墙，何足道哉？",
  ["$fengsui_heg__ruxiang1"] = "香虽怡人，然身已入局，此事……恐难隐瞒。",
  ["$fengsui_heg__ruxiang2"] = "金玉有价，此香无量；赠我以香，亦赠我以险。",
  ["$fengsui_heg__ruxiang3"] = "欲洗此香，却已入骨，情之一字，避无可避。",
  ["$fengsui_heg__ruxiang4"] = "有此香在身，虽处庙堂，亦如与卿同席。",
  ["~fengsui_heg__hanshou"] = "香消...玉殒...此情...来生再续.....",
}


return extension
