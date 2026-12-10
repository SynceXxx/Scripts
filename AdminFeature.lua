-- xAdminFeature.lua
-- SynceHub - Admin (153 UIverse Commands) & Overhead NameTag + Roles Engine
-- Hybrid Engine: Uses live Server Remote (AdminPanelRemote / TagAdmin) when present,
-- and runs a full 100% Client-Side Working & Visual Engine in ANY Roblox game!
-- PC & Mobile / Delta Executor / RuStudio compatible

local Feature = {}

-- ============================================
-- SERVICES
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")
local StarterGui = game:GetService("StarterGui")

-- ============================================
-- CONSTANTS & AUTHENTIC ASSETS
-- ============================================
local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50
local DEFAULT_FOV = 70
local SOUND_NOTIFY = "rbxassetid://6026984224"
local ICON_SUCCESS = "rbxassetid://140507950554297"
local ICON_WARNING = "rbxassetid://118025272389341"

-- UIverse Overhead NameTag authentic textures & icons
local TAG_TILE = "rbxassetid://6927295847"
local MIC_EMPTY = "rbxassetid://80823566171444"
local MIC_FILL = "rbxassetid://83738086212147"
local MIC_OFF = "rbxassetid://72527053858628"
local FILL_TOP, FILL_BOTTOM = 0.068, 0.662

-- Authentic UIverse Overhead Roles (100% ported from TagConfig)
Feature.BuiltInRoles = {
    { Key = "Owner",     Text = "👑 OWNER",     Icon = "rbxassetid://124446736009178", Plain = true, Color = Color3.fromRGB(255, 170, 0),  Light = Color3.fromRGB(255, 248, 170), Dark = Color3.fromRGB(110, 70, 0), Rank = 6 },
    { Key = "Developer", Text = "💻 DEVELOPER", Icon = "rbxassetid://136873082687123", Plain = true, Color = Color3.fromRGB(170, 70, 255), Light = Color3.fromRGB(230, 200, 255), Dark = Color3.fromRGB(55, 10, 95), Rank = 5 },
    { Key = "Admin",     Text = "🛡️ ADMIN",     Icon = "rbxassetid://110239817354277", Plain = true, Color = Color3.fromRGB(255, 35, 35),  Light = Color3.fromRGB(255, 170, 170), Dark = Color3.fromRGB(99, 13, 13), Rank = 4 },
    { Key = "Staff",     Text = "🔧 STAFF",     Icon = "rbxassetid://100185106264434", Plain = true, Color = Color3.fromRGB(40, 120, 255), Light = Color3.fromRGB(150, 225, 255), Dark = Color3.fromRGB(10, 28, 75), Rank = 3 },
    { Key = "YouTuber",  Text = "🎥 YOUTUBER",  Icon = "rbxassetid://116942013964611", Plain = true, Color = Color3.fromRGB(235, 0, 0),    Light = Color3.fromRGB(255, 110, 110), Dark = Color3.fromRGB(90, 0, 0),  Rank = 2 },
    { Key = "Member",    Text = "⭐ MEMBER",    Icon = "rbxassetid://82631651387408",  Plain = true, Color = Color3.fromRGB(40, 200, 80),  Light = Color3.fromRGB(190, 255, 190), Dark = Color3.fromRGB(10, 70, 25), Rank = 1 },
}

-- Authentic UIverse Custom Tag Color Swatches
Feature.CustomTagColors = {
    { Name = "Gold",   Color = Color3.fromRGB(255, 170, 0),   Light = Color3.fromRGB(255, 248, 170), Dark = Color3.fromRGB(110, 70, 0) },
    { Name = "Purple", Color = Color3.fromRGB(170, 70, 255),  Light = Color3.fromRGB(230, 200, 255), Dark = Color3.fromRGB(55, 10, 95) },
    { Name = "Red",    Color = Color3.fromRGB(255, 35, 35),   Light = Color3.fromRGB(255, 170, 170), Dark = Color3.fromRGB(99, 13, 13) },
    { Name = "Blue",   Color = Color3.fromRGB(40, 120, 255),  Light = Color3.fromRGB(150, 225, 255), Dark = Color3.fromRGB(10, 28, 75) },
    { Name = "Green",  Color = Color3.fromRGB(40, 200, 80),   Light = Color3.fromRGB(190, 255, 190), Dark = Color3.fromRGB(10, 70, 25) },
    { Name = "Pink",   Color = Color3.fromRGB(255, 70, 190),  Light = Color3.fromRGB(255, 200, 240), Dark = Color3.fromRGB(100, 10, 70) },
    { Name = "Cyan",   Color = Color3.fromRGB(0, 200, 230),   Light = Color3.fromRGB(190, 255, 255), Dark = Color3.fromRGB(0, 60, 80) },
    { Name = "White",  Color = Color3.fromRGB(190, 195, 210), Light = Color3.fromRGB(255, 255, 255), Dark = Color3.fromRGB(50, 52, 60) },
}

-- Authentic UIverse / HD Admin Default Emotes
Feature.DefaultEmotes = {
    { Id = "79795305221612",  Name = "Aura" },
    { Id = "129668542320076", Name = "Sit" },
    { Id = "107498554725527", Name = "FakeDeath" },
    { Id = "132367660388476", Name = "Shake" },
    { Id = "105730788757021", Name = "BirdBrain" },
    { Id = "3934988903",      Name = "FeetDance" },
    { Id = "79312439851071",  Name = "HotDance" },
    { Id = "139021427684680", Name = "TouchDance" },
}

-- Authentic Named Colors (for Paint, FogColor, LaserEyes, etc.)
local NAMED_COLORS = {
    red = Color3.fromRGB(235, 36, 48),
    crimson = Color3.fromRGB(185, 18, 30),
    orange = Color3.fromRGB(255, 130, 25),
    yellow = Color3.fromRGB(255, 220, 40),
    gold = Color3.fromRGB(255, 185, 0),
    green = Color3.fromRGB(40, 205, 85),
    lime = Color3.fromRGB(130, 245, 50),
    cyan = Color3.fromRGB(0, 215, 240),
    blue = Color3.fromRGB(40, 125, 255),
    darkblue = Color3.fromRGB(20, 50, 145),
    navy = Color3.fromRGB(20, 40, 115),
    purple = Color3.fromRGB(165, 65, 255),
    pink = Color3.fromRGB(255, 80, 190),
    magenta = Color3.fromRGB(220, 40, 200),
    white = Color3.fromRGB(255, 255, 255),
    gray = Color3.fromRGB(145, 145, 155),
    grey = Color3.fromRGB(145, 145, 155),
    black = Color3.fromRGB(18, 18, 22),
    brown = Color3.fromRGB(130, 80, 45),
}

-- ALL 153 Authentic UIverse Admin Commands (100% Ported!)
Feature.Commands = {
    { Name = "Fly", Tag = "Mod", Category = "Movement", Usage = ";fly me", Icon = "rbxassetid://91122938584674" },
    { Name = "NoClip", Tag = "Mod", Category = "Movement", Usage = ";noclip me", Icon = "rbxassetid://103429202255592" },
    { Name = "Speed", Tag = "Mod", Category = "Movement", Usage = ";speed me 50", Icon = "rbxassetid://87672752659319" },
    { Name = "God", Tag = "Mod", Category = "Movement", Usage = ";god me", Icon = "rbxassetid://113382075625158" },
    { Name = "Teleport", Tag = "Mod", Category = "Movement", Usage = ";teleport ", Icon = "rbxassetid://120097338544730" },
    { Name = "Bring", Tag = "Mod", Category = "Movement", Usage = ";bring ", Icon = "rbxassetid://92557082405951" },
    { Name = "Kill", Tag = "Mod", Category = "Movement", Usage = ";kill me", Icon = "rbxassetid://73993101092286" },
    { Name = "Explode", Tag = "Mod", Category = "Movement", Usage = ";explode me", Icon = "rbxassetid://97200229516673" },
    { Name = "Jail", Tag = "Fun", Category = "Troll", Usage = ";jail me", Icon = "rbxassetid://109813855335265" },
    { Name = "Ice", Tag = "Fun", Category = "Troll", Usage = ";ice me", Icon = "rbxassetid://131244626329118" },
    { Name = "LaserEyes", Tag = "Fun", Category = "Troll", Usage = ";lasereyes me red", Icon = "rbxassetid://125025840364983" },
    { Name = "Kick", Tag = "Mod", Category = "Moderation", Usage = ";kick ", Icon = "rbxassetid://119589429176073" },
    { Name = "Ban", Tag = "Admin", Category = "Moderation", Usage = ";ban ", Icon = "rbxassetid://137563828235691" },
    { Name = "Mute", Tag = "Mod", Category = "Moderation", Usage = ";mute ", Icon = "rbxassetid://90429746015459" },
    { Name = "Music", Tag = "Mod", Category = "World", Usage = ";music ", Icon = "rbxassetid://121579414075141" },
    { Name = "Disco", Tag = "Mod", Category = "World", Usage = ";disco", Icon = "rbxassetid://121611490946414" },
    { Name = "Sword", Tag = "Mod", Category = "Tools", Usage = ";sword me", Icon = "rbxassetid://90918398192880" },
    { Name = "Spin", Tag = "Fun", Category = "Fun", Usage = ";spin me 50", Icon = "rbxassetid://87672752659319" },
    { Name = "Sit", Tag = "Fun", Category = "Fun", Usage = ";sit me", Icon = "rbxassetid://87672752659319" },
    { Name = "Jump", Tag = "Fun", Category = "Fun", Usage = ";jump me", Icon = "rbxassetid://87672752659319" },
    { Name = "Fast", Tag = "Fun", Category = "Fun", Usage = ";fast me", Icon = "rbxassetid://87672752659319" },
    { Name = "Slow", Tag = "Fun", Category = "Fun", Usage = ";slow me", Icon = "rbxassetid://87672752659319" },
    { Name = "SuperJump", Tag = "Fun", Category = "Fun", Usage = ";superjump me", Icon = "rbxassetid://87672752659319" },
    { Name = "HeavyJump", Tag = "Fun", Category = "Fun", Usage = ";heavyjump me", Icon = "rbxassetid://87672752659319" },
    { Name = "Paint", Tag = "Fun", Category = "Fun", Usage = ";paint me red", Icon = "rbxassetid://93304164759240" },
    { Name = "Reflect", Tag = "Fun", Category = "Fun", Usage = ";reflect me 50", Icon = "rbxassetid://93304164759240" },
    { Name = "Material", Tag = "Fun", Category = "Fun", Usage = ";material me neon", Icon = "rbxassetid://93304164759240" },
    { Name = "Size", Tag = "Fun", Category = "Fun", Usage = ";size me 2", Icon = "rbxassetid://93304164759240" },
    { Name = "BigHead", Tag = "Fun", Category = "Fun", Usage = ";bighead me", Icon = "rbxassetid://93304164759240" },
    { Name = "SmallHead", Tag = "Fun", Category = "Fun", Usage = ";smallhead me", Icon = "rbxassetid://93304164759240" },
    { Name = "PotatoHead", Tag = "Fun", Category = "Fun", Usage = ";potatohead me", Icon = "rbxassetid://93304164759240" },
    { Name = "Dwarf", Tag = "Fun", Category = "Fun", Usage = ";dwarf me", Icon = "rbxassetid://93304164759240" },
    { Name = "Fat", Tag = "Fun", Category = "Fun", Usage = ";fat me", Icon = "rbxassetid://93304164759240" },
    { Name = "Depth", Tag = "Fun", Category = "Fun", Usage = ";depth me 2", Icon = "rbxassetid://93304164759240" },
    { Name = "Thin", Tag = "Fun", Category = "Fun", Usage = ";thin me", Icon = "rbxassetid://93304164759240" },
    { Name = "Height", Tag = "Fun", Category = "Fun", Usage = ";height me 2", Icon = "rbxassetid://93304164759240" },
    { Name = "Squash", Tag = "Fun", Category = "Fun", Usage = ";squash me", Icon = "rbxassetid://93304164759240" },
    { Name = "Invisible", Tag = "Fun", Category = "Fun", Usage = ";invisible me", Icon = "rbxassetid://93304164759240" },
    { Name = "Transparency", Tag = "Fun", Category = "Fun", Usage = ";transparency me 0.5", Icon = "rbxassetid://93304164759240" },
    { Name = "Shirt", Tag = "Fun", Category = "Fun", Usage = ";shirt me ", Icon = "rbxassetid://93304164759240" },
    { Name = "Pants", Tag = "Fun", Category = "Fun", Usage = ";pants me ", Icon = "rbxassetid://93304164759240" },
    { Name = "Accessory", Tag = "Fun", Category = "Fun", Usage = ";accessory me ", Icon = "rbxassetid://93304164759240" },
    { Name = "ClearHats", Tag = "Fun", Category = "Fun", Usage = ";clearhats me", Icon = "rbxassetid://93304164759240" },
    { Name = "Emotes", Tag = "Fun", Category = "Fun", Usage = ";emotes me", Icon = "rbxassetid://127793150014144" },
    { Name = "Emote", Tag = "Fun", Category = "Fun", Usage = ";emote me ", Icon = "rbxassetid://127793150014144" },
    { Name = "Insert", Tag = "Dev", Category = "Server", Usage = ";insert ", Icon = "rbxassetid://133270677027094" },
    { Name = "ForcePlace", Tag = "Dev", Category = "Server", Usage = ";forceplace me ", Icon = "rbxassetid://133270677027094" },
    { Name = "GlobalVote", Tag = "Dev", Category = "Server", Usage = ";globalvote ", Icon = "rbxassetid://133270677027094" },
    { Name = "Fling", Tag = "Fun", Category = "Troll", Usage = ";fling me", Icon = "rbxassetid://92557082405951" },
    { Name = "JumpHeight", Tag = "Mod", Category = "Movement", Usage = ";jumpheight me 50", Icon = "rbxassetid://113382075625158" },
    { Name = "Damage", Tag = "Mod", Category = "Movement", Usage = ";damage me 50", Icon = "rbxassetid://73993101092286" },
    { Name = "Heal", Tag = "Mod", Category = "Movement", Usage = ";heal me 50", Icon = "rbxassetid://113382075625158" },
    { Name = "Health", Tag = "Mod", Category = "Movement", Usage = ";health me 50", Icon = "rbxassetid://113382075625158" },
    { Name = "ForceField", Tag = "Mod", Category = "Movement", Usage = ";forcefield me", Icon = "rbxassetid://113382075625158" },
    { Name = "Respawn", Tag = "Mod", Category = "Movement", Usage = ";respawn me", Icon = "rbxassetid://112638250227177" },
    { Name = "Anchor", Tag = "Mod", Category = "Movement", Usage = ";anchor me", Icon = "rbxassetid://113382075625158" },
    { Name = "BodyTypeScale", Tag = "Mod", Category = "Movement", Usage = ";bodytypescale me 2", Icon = "rbxassetid://113382075625158" },
    { Name = "HeadSize", Tag = "Mod", Category = "Movement", Usage = ";headsize me 2", Icon = "rbxassetid://113382075625158" },
    { Name = "Width", Tag = "Mod", Category = "Movement", Usage = ";width me 2", Icon = "rbxassetid://113382075625158" },
    { Name = "Char", Tag = "Mod", Category = "Movement", Usage = ";char ", Icon = "rbxassetid://113382075625158" },
    { Name = "R15", Tag = "Mod", Category = "Movement", Usage = ";r15 me", Icon = "rbxassetid://113382075625158" },
    { Name = "R6", Tag = "Mod", Category = "Movement", Usage = ";r6 me", Icon = "rbxassetid://113382075625158" },
    { Name = "Punish", Tag = "Mod", Category = "Moderation", Usage = ";punish ", Icon = "rbxassetid://109813855335265" },
    { Name = "ServerBan", Tag = "Mod", Category = "Moderation", Usage = ";serverban ", Icon = "rbxassetid://137563828235691" },
    { Name = "UnServerBan", Tag = "Mod", Category = "Moderation", Usage = ";unserverban ", Icon = "rbxassetid://137563828235691" },
    { Name = "Follow", Tag = "Mod", Category = "Moderation", Usage = ";follow ", Icon = "rbxassetid://113142021354661" },
    { Name = "Team", Tag = "Mod", Category = "Moderation", Usage = ";team ", Icon = "rbxassetid://113142021354661" },
    { Name = "Hint", Tag = "Mod", Category = "Moderation", Usage = ";hint ", Icon = "rbxassetid://123520849828619" },
    { Name = "Notice", Tag = "Mod", Category = "Moderation", Usage = ";notice ", Icon = "rbxassetid://123520849828619" },
    { Name = "Message", Tag = "Mod", Category = "Moderation", Usage = ";message ", Icon = "rbxassetid://123520849828619" },
    { Name = "Profile", Tag = "Mod", Category = "Moderation", Usage = ";profile ", Icon = "rbxassetid://121631552396321" },
    { Name = "GiveServerRole", Tag = "Mod", Category = "Moderation", Usage = ";giveserverrole ", Icon = "rbxassetid://123520849828619" },
    { Name = "TakeServerRole", Tag = "Mod", Category = "Moderation", Usage = ";takeserverrole ", Icon = "rbxassetid://123520849828619" },
    { Name = "Ping", Tag = "Mod", Category = "Moderation", Usage = ";ping me", Icon = "rbxassetid://123334711588804" },
    { Name = "HideGuis", Tag = "Mod", Category = "Moderation", Usage = ";hideguis me", Icon = "rbxassetid://123334711588804" },
    { Name = "NightVision", Tag = "Mod", Category = "Moderation", Usage = ";nightvision me", Icon = "rbxassetid://123334711588804" },
    { Name = "Blur", Tag = "Mod", Category = "Moderation", Usage = ";blur me 50", Icon = "rbxassetid://123334711588804" },
    { Name = "View", Tag = "Mod", Category = "Moderation", Usage = ";view ", Icon = "rbxassetid://123334711588804" },
    { Name = "Name", Tag = "Mod", Category = "Moderation", Usage = ";name me ", Icon = "rbxassetid://123334711588804" },
    { Name = "HideName", Tag = "Mod", Category = "Moderation", Usage = ";hidename me", Icon = "rbxassetid://123334711588804" },
    { Name = "Title", Tag = "Mod", Category = "Moderation", Usage = ";title me ", Icon = "rbxassetid://123334711588804" },
    { Name = "Commands", Tag = "Mod", Category = "Moderation", Usage = ";commands me", Icon = "rbxassetid://123334711588804" },
    { Name = "Bans", Tag = "Mod", Category = "Moderation", Usage = ";bans me", Icon = "rbxassetid://123334711588804" },
    { Name = "Warns", Tag = "Mod", Category = "Moderation", Usage = ";warns me", Icon = "rbxassetid://123334711588804" },
    { Name = "Logs", Tag = "Mod", Category = "Moderation", Usage = ";logs me", Icon = "rbxassetid://123334711588804" },
    { Name = "Roles", Tag = "Mod", Category = "Moderation", Usage = ";roles me", Icon = "rbxassetid://123334711588804" },
    { Name = "Members", Tag = "Mod", Category = "Moderation", Usage = ";members me", Icon = "rbxassetid://121631552396321" },
    { Name = "Tasks", Tag = "Mod", Category = "Moderation", Usage = ";tasks me", Icon = "rbxassetid://123334711588804" },
    { Name = "Analytics", Tag = "Mod", Category = "Moderation", Usage = ";analytics me", Icon = "rbxassetid://123334711588804" },
    { Name = "YouSettings", Tag = "Mod", Category = "Moderation", Usage = ";yousettings me", Icon = "rbxassetid://123334711588804" },
    { Name = "GameSettings", Tag = "Mod", Category = "Moderation", Usage = ";gamesettings me", Icon = "rbxassetid://123334711588804" },
    { Name = "Pitch", Tag = "Mod", Category = "World", Usage = ";pitch 50", Icon = "rbxassetid://121579414075141" },
    { Name = "Volume", Tag = "Mod", Category = "World", Usage = ";volume 50", Icon = "rbxassetid://121579414075141" },
    { Name = "Time", Tag = "Mod", Category = "World", Usage = ";time 12", Icon = "rbxassetid://121611490946414" },
    { Name = "Fog", Tag = "Mod", Category = "World", Usage = ";fog 50", Icon = "rbxassetid://121611490946414" },
    { Name = "FogColor", Tag = "Mod", Category = "World", Usage = ";fogcolor red", Icon = "rbxassetid://121611490946414" },
    { Name = "FieldOfView", Tag = "Mod", Category = "World", Usage = ";fieldofview me 50", Icon = "rbxassetid://121611490946414" },
    { Name = "Clone", Tag = "Mod", Category = "World", Usage = ";clone me", Icon = "rbxassetid://121611490946414" },
    { Name = "Clear", Tag = "Mod", Category = "World", Usage = ";clear", Icon = "rbxassetid://121611490946414" },
    { Name = "Fly2", Tag = "Mod", Category = "Movement", Usage = ";fly2 me", Icon = "rbxassetid://91122938584674" },
    { Name = "Noclip2", Tag = "Mod", Category = "Movement", Usage = ";noclip2 me", Icon = "rbxassetid://103429202255592" },
    { Name = "Farland", Tag = "Mod", Category = "Movement", Usage = ";farland me", Icon = "rbxassetid://120097338544730" },
    { Name = "Apparate", Tag = "Mod", Category = "Movement", Usage = ";apparate me 50", Icon = "rbxassetid://120097338544730" },
    { Name = "GoTo", Tag = "Mod", Category = "Movement", Usage = ";goto ", Icon = "rbxassetid://120097338544730" },
    { Name = "HandTo", Tag = "Mod", Category = "Tools", Usage = ";handto me", Icon = "rbxassetid://90918398192880" },
    { Name = "Give", Tag = "Mod", Category = "Tools", Usage = ";give me ", Icon = "rbxassetid://90918398192880" },
    { Name = "GiveAll", Tag = "Mod", Category = "Tools", Usage = ";giveall me", Icon = "rbxassetid://90918398192880" },
    { Name = "Gear", Tag = "Mod", Category = "Tools", Usage = ";gear me ", Icon = "rbxassetid://90918398192880" },
    { Name = "BuildingTools", Tag = "Mod", Category = "Tools", Usage = ";buildingtools me", Icon = "rbxassetid://90918398192880" },
    { Name = "ClearBackpack", Tag = "Mod", Category = "Tools", Usage = ";clearbackpack me", Icon = "rbxassetid://90918398192880" },
    { Name = "ChangeStat", Tag = "Admin", Category = "Tools", Usage = ";changestat ", Icon = "rbxassetid://90585062575678" },
    { Name = "AddStat", Tag = "Admin", Category = "Tools", Usage = ";addstat ", Icon = "rbxassetid://90585062575678" },
    { Name = "SubtractStat", Tag = "Admin", Category = "Tools", Usage = ";subtractstat ", Icon = "rbxassetid://90585062575678" },
    { Name = "ResetStats", Tag = "Admin", Category = "Tools", Usage = ";resetstats ", Icon = "rbxassetid://90585062575678" },
    { Name = "PermBan", Tag = "Admin", Category = "Moderation", Usage = ";permban ", Icon = "rbxassetid://137563828235691" },
    { Name = "TimeBan", Tag = "Admin", Category = "Moderation", Usage = ";timeban ", Icon = "rbxassetid://137563828235691" },
    { Name = "Unban", Tag = "Admin", Category = "Moderation", Usage = ";unban ", Icon = "rbxassetid://137563828235691" },
    { Name = "ChatTag", Tag = "Admin", Category = "Chat", Usage = ";chattag ", Icon = "rbxassetid://133270677027094" },
    { Name = "ChatTagColor", Tag = "Admin", Category = "Chat", Usage = ";chattagcolor ", Icon = "rbxassetid://133270677027094" },
    { Name = "ChatName", Tag = "Admin", Category = "Chat", Usage = ";chatname ", Icon = "rbxassetid://133270677027094" },
    { Name = "ChatNameColor", Tag = "Admin", Category = "Chat", Usage = ";chatnamecolor ", Icon = "rbxassetid://133270677027094" },
    { Name = "BubbleChat", Tag = "Admin", Category = "Chat", Usage = ";bubblechat ", Icon = "rbxassetid://133270677027094" },
    { Name = "SystemMessage", Tag = "Admin", Category = "Chat", Usage = ";systemmessage ", Icon = "rbxassetid://133270677027094" },
    { Name = "SaveMap", Tag = "Admin", Category = "World", Usage = ";savemap", Icon = "rbxassetid://112638250227177" },
    { Name = "LoadMap", Tag = "Admin", Category = "World", Usage = ";loadmap", Icon = "rbxassetid://112638250227177" },
    { Name = "LockMap", Tag = "Admin", Category = "World", Usage = ";lockmap", Icon = "rbxassetid://112638250227177" },
    { Name = "LockCharacter", Tag = "Admin", Category = "World", Usage = ";lockcharacter ", Icon = "rbxassetid://112638250227177" },
    { Name = "CreateTeam", Tag = "Admin", Category = "World", Usage = ";createteam red", Icon = "rbxassetid://112638250227177" },
    { Name = "RemoveTeam", Tag = "Admin", Category = "World", Usage = ";removeteam ", Icon = "rbxassetid://112638250227177" },
    { Name = "CreateStat", Tag = "Admin", Category = "World", Usage = ";createstat ", Icon = "rbxassetid://112638250227177" },
    { Name = "RemoveStat", Tag = "Admin", Category = "World", Usage = ";removestat ", Icon = "rbxassetid://112638250227177" },
    { Name = "SellPass", Tag = "Admin", Category = "Tools", Usage = ";sellpass ", Icon = "rbxassetid://90585062575678" },
    { Name = "SellAsset", Tag = "Admin", Category = "Tools", Usage = ";sellasset ", Icon = "rbxassetid://90585062575678" },
    { Name = "SellHat", Tag = "Admin", Category = "Tools", Usage = ";sellhat ", Icon = "rbxassetid://90585062575678" },
    { Name = "SellBundle", Tag = "Admin", Category = "Tools", Usage = ";sellbundle ", Icon = "rbxassetid://90585062575678" },
    { Name = "SellProduct", Tag = "Admin", Category = "Tools", Usage = ";sellproduct ", Icon = "rbxassetid://90585062575678" },
    { Name = "GivePermRole", Tag = "Admin", Category = "Chat", Usage = ";givepermrole ", Icon = "rbxassetid://81521914164550" },
    { Name = "TakePermRole", Tag = "Admin", Category = "Chat", Usage = ";takepermrole ", Icon = "rbxassetid://81521914164550" },
    { Name = "ServerMessage", Tag = "Admin", Category = "Chat", Usage = ";servermessage ", Icon = "rbxassetid://81521914164550" },
    { Name = "PrivateMessage", Tag = "Admin", Category = "Chat", Usage = ";privatemessage ", Icon = "rbxassetid://81521914164550" },
    { Name = "ServerPrivateMessage", Tag = "Admin", Category = "Chat", Usage = ";serverprivatemessage ", Icon = "rbxassetid://81521914164550" },
    { Name = "Alert", Tag = "Admin", Category = "Chat", Usage = ";alert ", Icon = "rbxassetid://81521914164550" },
    { Name = "ServerAlert", Tag = "Admin", Category = "Chat", Usage = ";serveralert ", Icon = "rbxassetid://81521914164550" },
    { Name = "CountdownHint", Tag = "Admin", Category = "Chat", Usage = ";countdownhint ", Icon = "rbxassetid://81521914164550" },
    { Name = "CountdownNotice", Tag = "Admin", Category = "Chat", Usage = ";countdownnotice ", Icon = "rbxassetid://81521914164550" },
    { Name = "ServerCountdownNotice", Tag = "Admin", Category = "Chat", Usage = ";servercountdownnotice ", Icon = "rbxassetid://81521914164550" },
    { Name = "Vote", Tag = "Admin", Category = "Chat", Usage = ";vote ", Icon = "rbxassetid://81521914164550" },
    { Name = "Shutdown", Tag = "Admin", Category = "Chat", Usage = ";shutdown", Icon = "rbxassetid://81521914164550" },
    { Name = "LockServer", Tag = "Admin", Category = "Chat", Usage = ";lockserver ", Icon = "rbxassetid://81521914164550" },
    { Name = "Place", Tag = "Admin", Category = "Chat", Usage = ";place ", Icon = "rbxassetid://81521914164550" },
    { Name = "ClearAll", Tag = "Admin", Category = "Chat", Usage = ";clearall", Icon = "rbxassetid://81521914164550" },
    { Name = "Control", Tag = "Owner", Category = "Server", Usage = ";control", Icon = "rbxassetid://90585062575678" },
    { Name = "Reset", Tag = "Player", Category = "Server", Usage = ";reset me", Icon = "rbxassetid://112638250227177" },
}

-- ============================================
-- STATE TABLES
-- ============================================
local Config, State
local Connections = {}
local notifCounter = 0
local currentWalkSpeed = DEFAULT_WALKSPEED
local currentJumpPower = DEFAULT_JUMPPOWER
local isRejoining = false

-- Active effect & runtime objects
local ActiveEffects = {} -- [uid] = { UID, Command, Target, Stop = fn }
local CommandLogs = {}   -- { Time, Who, What, Mode }
local LocalBans = {}     -- [lowerName] = { User, Reason, Duration, Time }
local SpawnedObjects = {}
local activeEmoteTrack = nil
local activeMusicSound = nil
local savedLighting = nil
local blurInstance = nil

-- Fly / NoClip / Spin / God / Follow / Disco / LaserEyes states
local flyEnabled = false
local flySpeed = 60
local noclipEnabled = false
local godEnabled = false
local spinEnabled = false
local spinSpeed = 50
local discoEnabled = false
local nightVisionEnabled = false
local followTarget = nil
local laserEnabled = false
local laserColor = Color3.fromRGB(235, 36, 48)
local laserParts = {}

-- Overhead NameTag runtime state
local tagHolder = nil
local renderedTags = {}      -- [player] = { Player, Gui, Badges, Flag, FlagBox, NameLabel, NameGrad, Mic, Conns }
local assignedRoles = {}     -- [userId] = roleKey or "" (hidden)
local assignedCountries = {} -- [userId] = "ID"
local customTags = {}        -- { { Key, Name, Icon, ColorIndex } }
local roleByKey = {}         -- rebuilt from BuiltInRoles + customTags
local tagListeners = {}

-- ============================================
-- INTERNAL HELPERS
-- ============================================
local function getLocalPlayer()
    return Players.LocalPlayer
end

local function getCharacterParts(player)
    local p = player or getLocalPlayer()
    local character = p and p.Character
    if not character then
        return nil, nil, nil
    end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    return character, hrp, humanoid
end

local function playNotifySound(isSuccess)
    pcall(function()
        local sound = Instance.new("Sound")
        sound.SoundId = SOUND_NOTIFY
        sound.Volume = isSuccess and 0.5 or 0.4
        sound.Parent = SoundService
        sound:Play()
        Debris:AddItem(sound, 2)
    end)
end

local function copyToClipboard(text)
    local copyFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if type(copyFn) ~= "function" then
        return false
    end
    local ok = pcall(copyFn, text)
    return ok
end

local function getAdminRemote()
    if Config and Config.UseServerRemote == false then
        return nil
    end
    local r = ReplicatedStorage:FindFirstChild("AdminPanelRemote")
    if r and r:IsA("RemoteFunction") then
        return r
    end
    return nil
end

local function getTagRemote()
    if Config and Config.UseServerRemote == false then
        return nil
    end
    local folder = ReplicatedStorage:FindFirstChild("OverheadTags")
    local r = folder and folder:FindFirstChild("TagAdmin")
    if r and r:IsA("RemoteFunction") then
        return r
    end
    return nil
end

function Feature.hasServerAdmin()
    return ReplicatedStorage:FindFirstChild("AdminPanelRemote") ~= nil
end

function Feature.hasServerNameTag()
    local folder = ReplicatedStorage:FindFirstChild("OverheadTags")
    return (folder and folder:FindFirstChild("TagAdmin")) ~= nil
end

local function parseColor(str)
    if typeof(str) == "Color3" then return str end
    if type(str) ~= "string" then return Color3.fromRGB(235, 36, 48) end
    local low = str:lower():gsub("%s+", "")
    if NAMED_COLORS[low] then return NAMED_COLORS[low] end
    local r, g, b = low:match("^(%d+),(%d+),(%d+)$")
    if r and g and b then
        return Color3.fromRGB(math.clamp(tonumber(r), 0, 255), math.clamp(tonumber(g), 0, 255), math.clamp(tonumber(b), 0, 255))
    end
    local ok, bc = pcall(function() return BrickColor.new(str).Color end)
    if ok and typeof(bc) == "Color3" then return bc end
    return Color3.fromRGB(235, 36, 48)
end

local function parseMaterial(str)
    if type(str) ~= "string" then return Enum.Material.Neon end
    local low = str:lower():gsub("%s+", "")
    for _, mat in ipairs(Enum.Material:GetEnumItems()) do
        if mat.Name:lower() == low then
            return mat
        end
    end
    return Enum.Material.Neon
end

local function resolveTargets(token)
    local lp = getLocalPlayer()
    if not token or token == "" or token:lower() == "me" then
        return lp and { lp } or {}
    end
    local low = token:lower():gsub("^@", "")
    if low == "all" then
        return Players:GetPlayers()
    elseif low == "others" then
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then table.insert(list, p) end
        end
        return list
    elseif low == "random" then
        local all = Players:GetPlayers()
        if #all > 0 then
            return { all[math.random(1, #all)] }
        end
        return {}
    end
    local matches = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower() == low or p.DisplayName:lower() == low then
            return { p }
        end
        if p.Name:lower():sub(1, #low) == low or p.DisplayName:lower():sub(1, #low) == low then
            table.insert(matches, p)
        end
    end
    if #matches > 0 then return matches end
    return lp and { lp } or {}
end

local function registerEffect(uid, cmdName, targetName, stopFn)
    if ActiveEffects[uid] and ActiveEffects[uid].Stop then
        pcall(ActiveEffects[uid].Stop)
    end
    ActiveEffects[uid] = {
        UID = uid,
        Command = cmdName,
        Target = targetName or "Me",
        Stop = stopFn,
    }
end

local function clearEffect(uid)
    local eff = ActiveEffects[uid]
    if eff then
        ActiveEffects[uid] = nil
        if eff.Stop then
            pcall(eff.Stop)
        end
        return true
    end
    return false
end

local function pushLog(cmdText, modeLabel)
    local lp = getLocalPlayer()
    table.insert(CommandLogs, 1, {
        Time = os.date("%H:%M:%S"),
        Who = lp and lp.Name or "Local",
        What = tostring(cmdText),
        Mode = modeLabel or "Client",
    })
    if #CommandLogs > 120 then
        table.remove(CommandLogs)
    end
end

local function removeFromNotifQueue(frame)
    if not State or not State.NotifQueue then return end
    for idx, item in ipairs(State.NotifQueue) do
        if item == frame then
            table.remove(State.NotifQueue, idx)
            break
        end
    end
end

-- ============================================
-- BREAK & EGGS RED / BLACK / WHITE NOTIFICATION
-- ============================================
function Feature.showNotification(message, isSuccess)
    if not State or not State.G or not State.G.Parent then
        return
    end

    playNotifySound(isSuccess)

    task.spawn(function()
        local gui = State and State.G
        if not gui or not gui.Parent then return end

        local container = gui:FindFirstChild("NotifContainer")
        if not container then
            container = Instance.new("Frame")
            container.Name = "NotifContainer"
            container.Size = UDim2.new(0, 260, 1, -20)
            container.Position = UDim2.new(1, -270, 0, 10)
            container.BackgroundTransparency = 1
            container.ZIndex = 1000
            container.Parent = gui

            local layout = Instance.new("UIListLayout")
            layout.Padding = UDim.new(0, 8)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.VerticalAlignment = Enum.VerticalAlignment.Top
            layout.Parent = container
        end

        notifCounter = notifCounter + 1

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 0)
        frame.Position = UDim2.new(1, 20, 0, 0)
        frame.BackgroundTransparency = 1
        frame.ClipsDescendants = false
        frame.ZIndex = 1001
        frame.LayoutOrder = notifCounter
        frame.Parent = container

        table.insert(State.NotifQueue, frame)

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -6, 1, -6)
        card.Position = UDim2.new(0, 3, 0, 3)
        card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 1002
        card.Parent = frame

        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, 8)
        cardCorner.Parent = card

        local cardGrad = Instance.new("UIGradient")
        cardGrad.Rotation = -90
        if isSuccess then
            cardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 24, 28)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(54, 54, 62)),
            })
        else
            cardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 14, 24)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 38, 50)),
            })
        end
        cardGrad.Parent = card

        local outerStroke = Instance.new("UIStroke")
        outerStroke.Color = Color3.fromRGB(10, 10, 12)
        outerStroke.Thickness = 3
        outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        outerStroke.Parent = card

        local innerStroke = Instance.new("UIStroke")
        innerStroke.Color = isSuccess and Color3.fromRGB(235, 42, 54) or Color3.fromRGB(255, 220, 222)
        innerStroke.Thickness = 1.6
        innerStroke.Transparency = 0.2
        innerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        pcall(function() innerStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
        innerStroke.Parent = card

        local studs = Instance.new("ImageLabel")
        studs.Size = UDim2.new(1, 0, 1, 0)
        studs.Position = UDim2.new(0.5, 0, 0.5, 0)
        studs.AnchorPoint = Vector2.new(0.5, 0.5)
        studs.BackgroundTransparency = 1
        studs.Image = "rbxassetid://71341488106671"
        studs.ImageTransparency = 0.78
        studs.ScaleType = Enum.ScaleType.Tile
        studs.TileSize = UDim2.new(0, 36, 0, 36)
        studs.ZIndex = 1003
        studs.Parent = card

        local glassTop = Instance.new("Frame")
        glassTop.Size = UDim2.new(1, -4, 0.46, 0)
        glassTop.Position = UDim2.new(0, 2, 0, 2)
        glassTop.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        glassTop.BackgroundTransparency = 0.85
        glassTop.BorderSizePixel = 0
        glassTop.ZIndex = 1003
        glassTop.Parent = card

        local badge = Instance.new("Frame")
        badge.Size = UDim2.new(0, 28, 0, 28)
        badge.Position = UDim2.new(0, 9, 0.5, -14)
        badge.BackgroundColor3 = isSuccess and Color3.fromRGB(215, 28, 40) or Color3.fromRGB(14, 14, 18)
        badge.BackgroundTransparency = isSuccess and 0.1 or 0.28
        badge.BorderSizePixel = 0
        badge.ZIndex = 1004
        badge.Parent = card

        local badgeCorner = Instance.new("UICorner")
        badgeCorner.CornerRadius = UDim.new(0, 7)
        badgeCorner.Parent = badge

        local badgeStroke = Instance.new("UIStroke")
        badgeStroke.Color = Color3.fromRGB(0, 0, 0)
        badgeStroke.Thickness = 2
        badgeStroke.Parent = badge

        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.new(0, 16, 0, 16)
        icon.Position = UDim2.new(0.5, -8, 0.5, -8)
        icon.BackgroundTransparency = 1
        icon.Image = isSuccess and ICON_SUCCESS or ICON_WARNING
        icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        icon.ZIndex = 1005
        icon.Parent = badge

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -48, 1, 0)
        label.Position = UDim2.new(0, 44, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = tostring(message)
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        local okFont = pcall(function()
            label.FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
        end)
        if not okFont then label.Font = Enum.Font.FredokaOne end
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextWrapped = true
        label.ZIndex = 1005
        label.Parent = card

        local labelStroke = Instance.new("UIStroke")
        labelStroke.Color = Color3.fromRGB(15, 15, 18)
        labelStroke.Thickness = 2.2
        labelStroke.Parent = label

        TweenService:Create(frame, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(1, 0, 0, 46),
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()

        task.wait(2.5)
        if not frame.Parent then removeFromNotifQueue(frame) return end

        TweenService:Create(card, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(studs, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { ImageTransparency = 1 }):Play()
        TweenService:Create(glassTop, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(badge, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(badgeStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
        TweenService:Create(label, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { TextTransparency = 1 }):Play()
        TweenService:Create(labelStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
        TweenService:Create(icon, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { ImageTransparency = 1 }):Play()
        TweenService:Create(outerStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
        TweenService:Create(innerStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()

        task.wait(0.25)
        if not frame.Parent then removeFromNotifQueue(frame) return end
        TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Quad), { Size = UDim2.new(1, 0, 0, 0) }):Play()
        task.wait(0.23)
        if frame.Parent then frame:Destroy() end
        removeFromNotifQueue(frame)
    end)
end

-- ============================================
-- VISUAL BANNER / HINT / MESSAGE / VOTE CARDS
-- ============================================
function Feature.showBanner(titleText, bodyText, duration)
    if not State or not State.G or not State.G.Parent then return end
    task.spawn(function()
        local gui = State.G
        local old = gui:FindFirstChild("SynceBanner")
        if old then old:Destroy() end

        local card = Instance.new("Frame")
        card.Name = "SynceBanner"
        card.AnchorPoint = Vector2.new(0.5, 0)
        card.Size = UDim2.new(0, 320, 0, 74)
        card.Position = UDim2.new(0.5, 0, 0, -90)
        card.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 1200
        card.Parent = gui

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 10)
        c.Parent = card

        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(235, 36, 48)
        st.Thickness = 2.6
        st.Parent = card

        local topBar = Instance.new("Frame")
        topBar.Size = UDim2.new(1, 0, 0, 26)
        topBar.BackgroundColor3 = Color3.fromRGB(215, 26, 38)
        topBar.BorderSizePixel = 0
        topBar.ZIndex = 1201
        topBar.Parent = card

        local tLbl = Instance.new("TextLabel")
        tLbl.Size = UDim2.new(1, -16, 1, 0)
        tLbl.Position = UDim2.new(0, 8, 0, 0)
        tLbl.BackgroundTransparency = 1
        tLbl.Text = tostring(titleText or "ANNOUNCEMENT")
        tLbl.TextColor3 = Color3.new(1, 1, 1)
        tLbl.Font = Enum.Font.GothamBlack
        tLbl.TextSize = 13
        tLbl.ZIndex = 1202
        tLbl.Parent = topBar

        local bLbl = Instance.new("TextLabel")
        bLbl.Size = UDim2.new(1, -18, 1, -30)
        bLbl.Position = UDim2.new(0, 9, 0, 28)
        bLbl.BackgroundTransparency = 1
        bLbl.Text = tostring(bodyText or "")
        bLbl.TextColor3 = Color3.fromRGB(245, 245, 250)
        bLbl.Font = Enum.Font.GothamBold
        bLbl.TextSize = 13
        bLbl.TextWrapped = true
        bLbl.ZIndex = 1202
        bLbl.Parent = card

        TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, 0, 0, 56),
        }):Play()

        task.wait(duration or 4)
        if card.Parent then
            TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = UDim2.new(0.5, 0, 0, -90),
            }):Play()
            task.wait(0.26)
            if card.Parent then card:Destroy() end
        end
    end)
end

-- ============================================
-- CLIENT-SIDE WORKING ADMIN MECHANICS
-- ============================================

-- WalkSpeed
function Feature.setWalkSpeed(speed, silent)
    local parsedSpeed = tonumber(speed)
    if not parsedSpeed then return end
    currentWalkSpeed = parsedSpeed
    if Config then Config.WalkSpeed = parsedSpeed end

    local function apply()
        local _, _, hum = getCharacterParts()
        if hum and hum.WalkSpeed ~= currentWalkSpeed then
            hum.WalkSpeed = currentWalkSpeed
        end
    end
    pcall(apply)

    if currentWalkSpeed == DEFAULT_WALKSPEED then
        if Connections.WalkSpeed then
            Connections.WalkSpeed:Disconnect()
            Connections.WalkSpeed = nil
        end
        ActiveEffects.WalkSpeed = nil
    else
        if not Connections.WalkSpeed then
            Connections.WalkSpeed = RunService.Heartbeat:Connect(function() pcall(apply) end)
        end
        ActiveEffects.WalkSpeed = {
            UID = "WalkSpeed",
            Command = "Speed (" .. tostring(currentWalkSpeed) .. ")",
            Target = "Me",
            Stop = function() Feature.setWalkSpeed(DEFAULT_WALKSPEED, true) end,
        }
    end

    if not silent then
        Feature.showNotification("WalkSpeed set to " .. tostring(currentWalkSpeed), true)
    end
end

-- JumpPower / JumpHeight
function Feature.setJumpPower(power, silent)
    local val = tonumber(power)
    if not val then return end
    currentJumpPower = val
    if Config then Config.JumpPower = val end

    local function apply()
        local _, _, hum = getCharacterParts()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = currentJumpPower
            hum.JumpHeight = math.max(1, currentJumpPower * 0.144)
        end
    end
    pcall(apply)

    if currentJumpPower == DEFAULT_JUMPPOWER then
        if Connections.JumpPower then
            Connections.JumpPower:Disconnect()
            Connections.JumpPower = nil
        end
        ActiveEffects.JumpPower = nil
    else
        if not Connections.JumpPower then
            Connections.JumpPower = RunService.Heartbeat:Connect(function() pcall(apply) end)
        end
        ActiveEffects.JumpPower = {
            UID = "JumpPower",
            Command = "Jump (" .. tostring(currentJumpPower) .. ")",
            Target = "Me",
            Stop = function() Feature.setJumpPower(DEFAULT_JUMPPOWER, true) end,
        }
    end

    if not silent then
        Feature.showNotification("JumpPower set to " .. tostring(currentJumpPower), true)
    end
end

-- Smooth Camera-Relative Fly (PC WASD + Mobile Thumbstick!)
function Feature.setFly(enabled, customSpeed, silent)
    if customSpeed and tonumber(customSpeed) then
        flySpeed = math.clamp(tonumber(customSpeed), 10, 300)
        if Config then Config.FlySpeed = flySpeed end
    end

    flyEnabled = enabled == true

    if Connections.Fly then
        Connections.Fly:Disconnect()
        Connections.Fly = nil
    end

    local char, hrp, hum = getCharacterParts()
    if not flyEnabled then
        if hum then
            pcall(function() hum.PlatformStand = false end)
        end
        if hrp then
            local bv = hrp:FindFirstChild("SynceFlyVel")
            if bv then bv:Destroy() end
            local bg = hrp:FindFirstChild("SynceFlyGyro")
            if bg then bg:Destroy() end
        end
        ActiveEffects.Fly = nil
        if not silent then Feature.showNotification("Fly disabled", true) end
        return
    end

    if not (char and hrp and hum) then
        flyEnabled = false
        if not silent then Feature.showNotification("Character not ready!", false) end
        return
    end

    local bv = hrp:FindFirstChild("SynceFlyVel") or Instance.new("BodyVelocity")
    bv.Name = "SynceFlyVel"
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp

    local bg = hrp:FindFirstChild("SynceFlyGyro") or Instance.new("BodyGyro")
    bg.Name = "SynceFlyGyro"
    bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bg.P = 25000
    bg.D = 1200
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp

    hum.PlatformStand = true

    Connections.Fly = RunService.RenderStepped:Connect(function()
        local c, root, h = getCharacterParts()
        if not (flyEnabled and c and root and h) then return end
        local cam = workspace.CurrentCamera
        if not cam then return end

        local v = root:FindFirstChild("SynceFlyVel")
        local g = root:FindFirstChild("SynceFlyGyro")
        if not (v and g) then return end

        h.PlatformStand = true
        g.CFrame = cam.CFrame

        local move = Vector3.zero
        -- Works on BOTH Mobile Virtual Thumbstick AND PC WASD via Humanoid.MoveDirection!
        local moveDir = h.MoveDirection
        if moveDir.Magnitude > 0.05 then
            local camLook = cam.CFrame.LookVector
            local camRight = cam.CFrame.RightVector
            local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
            local flatRight = Vector3.new(camRight.X, 0, camRight.Z)
            local fwdAmt = flatLook.Magnitude > 0.01 and moveDir:Dot(flatLook.Unit) or 0
            local rightAmt = flatRight.Magnitude > 0.01 and moveDir:Dot(flatRight.Unit) or 0
            move = camLook * fwdAmt + camRight * rightAmt
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
            move = move + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
            move = move - Vector3.new(0, 1, 0)
        end

        local spd = (Config and tonumber(Config.FlySpeed)) or flySpeed
        if move.Magnitude > 0.01 then
            v.Velocity = move.Unit * spd
        else
            v.Velocity = Vector3.zero
        end
    end)

    ActiveEffects.Fly = {
        UID = "Fly",
        Command = "Fly (Speed " .. tostring(flySpeed) .. ")",
        Target = "Me",
        Stop = function() Feature.setFly(false, nil, true) end,
    }

    if not silent then Feature.showNotification("Fly enabled! (Speed " .. tostring(flySpeed) .. ")", true) end
end

-- NoClip
function Feature.setNoClip(enabled, silent)
    noclipEnabled = enabled == true
    if Connections.NoClip then
        Connections.NoClip:Disconnect()
        Connections.NoClip = nil
    end

    if not noclipEnabled then
        local char = getCharacterParts()
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    if p.Name == "HumanoidRootPart" or p.Name == "Torso" or p.Name == "UpperTorso" or p.Name == "LowerTorso" or p.Name == "Head" then
                        p.CanCollide = true
                    end
                end
            end
        end
        ActiveEffects.NoClip = nil
        if not silent then Feature.showNotification("NoClip disabled", true) end
        return
    end

    Connections.NoClip = RunService.Stepped:Connect(function()
        local char = getCharacterParts()
        if not char then return end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                p.CanCollide = false
            end
        end
    end)

    ActiveEffects.NoClip = {
        UID = "NoClip",
        Command = "NoClip",
        Target = "Me",
        Stop = function() Feature.setNoClip(false, true) end,
    }
    if not silent then Feature.showNotification("NoClip enabled!", true) end
end

-- God Mode (client health refill + visual ForceField)
function Feature.setGod(enabled, silent)
    godEnabled = enabled == true
    if Connections.God then
        Connections.God:Disconnect()
        Connections.God = nil
    end
    local char, _, hum = getCharacterParts()
    if not godEnabled then
        if char then
            local ff = char:FindFirstChild("SynceGodFF")
            if ff then ff:Destroy() end
        end
        ActiveEffects.God = nil
        if not silent then Feature.showNotification("God mode disabled", true) end
        return
    end

    if char then
        if not char:FindFirstChild("SynceGodFF") then
            local ff = Instance.new("ForceField")
            ff.Name = "SynceGodFF"
            ff.Visible = true
            ff.Parent = char
        end
    end
    if hum then
        hum.MaxHealth = math.max(hum.MaxHealth, 100)
        hum.Health = hum.MaxHealth
    end
    Connections.God = RunService.Heartbeat:Connect(function()
        local _, _, h = getCharacterParts()
        if h and h.Health < h.MaxHealth then
            h.Health = h.MaxHealth
        end
    end)

    ActiveEffects.God = {
        UID = "God",
        Command = "God Mode",
        Target = "Me",
        Stop = function() Feature.setGod(false, true) end,
    }
    if not silent then Feature.showNotification("God Mode enabled!", true) end
end

-- Spin
function Feature.setSpin(enabled, speedVal, silent)
    spinEnabled = enabled == true
    if speedVal and tonumber(speedVal) then
        spinSpeed = tonumber(speedVal)
    end
    if Connections.Spin then
        Connections.Spin:Disconnect()
        Connections.Spin = nil
    end
    if not spinEnabled then
        ActiveEffects.Spin = nil
        if not silent then Feature.showNotification("Spin stopped", true) end
        return
    end

    Connections.Spin = RunService.RenderStepped:Connect(function(dt)
        local _, hrp = getCharacterParts()
        if hrp then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(spinSpeed * 8) * dt, 0)
        end
    end)

    ActiveEffects.Spin = {
        UID = "Spin",
        Command = "Spin (" .. tostring(spinSpeed) .. ")",
        Target = "Me",
        Stop = function() Feature.setSpin(false, nil, true) end,
    }
    if not silent then Feature.showNotification("Spinning at " .. tostring(spinSpeed) .. "!", true) end
end

-- Follow Player
function Feature.setFollow(targetPlayer, silent)
    if Connections.Follow then
        Connections.Follow:Disconnect()
        Connections.Follow = nil
    end
    followTarget = targetPlayer
    if not targetPlayer then
        ActiveEffects.Follow = nil
        if not silent then Feature.showNotification("Stopped following", true) end
        return
    end

    Connections.Follow = RunService.Heartbeat:Connect(function()
        if not followTarget or not followTarget.Parent then
            Feature.setFollow(nil, true)
            return
        end
        local _, myRoot = getCharacterParts()
        local _, tRoot = getCharacterParts(followTarget)
        if myRoot and tRoot then
            local targetPos = tRoot.CFrame * CFrame.new(0, 0, 4)
            if (myRoot.Position - targetPos.Position).Magnitude > 3 then
                myRoot.CFrame = targetPos
            end
        end
    end)

    ActiveEffects.Follow = {
        UID = "Follow",
        Command = "Follow",
        Target = targetPlayer.Name,
        Stop = function() Feature.setFollow(nil, true) end,
    }
    if not silent then Feature.showNotification("Following " .. targetPlayer.DisplayName, true) end
end

-- Spectate / View Player
function Feature.setView(targetPlayer, silent)
    local cam = workspace.CurrentCamera
    if not cam then return end
    if not targetPlayer or targetPlayer == getLocalPlayer() then
        local _, _, myHum = getCharacterParts()
        if myHum then cam.CameraSubject = myHum end
        ActiveEffects.View = nil
        if not silent then Feature.showNotification("Camera reset to self", true) end
        return
    end
    local _, _, tHum = getCharacterParts(targetPlayer)
    if tHum then
        cam.CameraSubject = tHum
        ActiveEffects.View = {
            UID = "View",
            Command = "View",
            Target = targetPlayer.Name,
            Stop = function() Feature.setView(nil, true) end,
        }
        if not silent then Feature.showNotification("Viewing " .. targetPlayer.DisplayName, true) end
    else
        if not silent then Feature.showNotification("Target character not loaded!", false) end
    end
end

-- Visual Jail Cage (UIverse Crimson/Black Neon Bars!)
local function createVisualJail(targetPlayer)
    local char, hrp = getCharacterParts(targetPlayer)
    if not (char and hrp) then return false end

    local cageName = "SynceJail_" .. targetPlayer.Name
    local old = workspace:FindFirstChild(cageName)
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = cageName

    local center = hrp.Position
    local w, h = 6, 7.5

    local function makePart(name, size, cf, color, mat, trans)
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored = true
        p.CanCollide = true
        p.Size = size
        p.CFrame = cf
        p.Color = color
        p.Material = mat
        p.Transparency = trans or 0
        p.Parent = model
        return p
    end

    -- Floor & Roof
    makePart("Floor", Vector3.new(w, 0.5, w), CFrame.new(center + Vector3.new(0, -3.2, 0)), Color3.fromRGB(22, 22, 26), Enum.Material.SmoothPlastic, 0)
    makePart("Roof", Vector3.new(w, 0.5, w), CFrame.new(center + Vector3.new(0, h - 3.2, 0)), Color3.fromRGB(22, 22, 26), Enum.Material.SmoothPlastic, 0)

    -- Crimson Neon Corner Pillars + Steel Bars
    local half = w * 0.5 - 0.25
    for _, sx in ipairs({ -1, 1 }) do
        for _, sz in ipairs({ -1, 1 }) do
            makePart("Pillar", Vector3.new(0.45, h, 0.45), CFrame.new(center + Vector3.new(sx * half, h * 0.5 - 3.2, sz * half)), Color3.fromRGB(235, 36, 48), Enum.Material.Neon, 0.1)
        end
    end
    for i = -1, 1 do
        local off = i * 1.35
        makePart("BarF", Vector3.new(0.22, h, 0.22), CFrame.new(center + Vector3.new(off, h * 0.5 - 3.2, half)), Color3.fromRGB(190, 195, 205), Enum.Material.Metal, 0)
        makePart("BarB", Vector3.new(0.22, h, 0.22), CFrame.new(center + Vector3.new(off, h * 0.5 - 3.2, -half)), Color3.fromRGB(190, 195, 205), Enum.Material.Metal, 0)
        makePart("BarL", Vector3.new(0.22, h, 0.22), CFrame.new(center + Vector3.new(-half, h * 0.5 - 3.2, off)), Color3.fromRGB(190, 195, 205), Enum.Material.Metal, 0)
        makePart("BarR", Vector3.new(0.22, h, 0.22), CFrame.new(center + Vector3.new(half, h * 0.5 - 3.2, off)), Color3.fromRGB(190, 195, 205), Enum.Material.Metal, 0)
    end

    model.Parent = workspace
    table.insert(SpawnedObjects, model)

    registerEffect("Jail_" .. targetPlayer.Name, "Jail", targetPlayer.Name, function()
        if model and model.Parent then model:Destroy() end
    end)
    return true
end

-- Visual Ice Block
local function createVisualIce(targetPlayer)
    local char, hrp = getCharacterParts(targetPlayer)
    if not (char and hrp) then return false end

    local iceName = "SynceIce_" .. targetPlayer.Name
    local old = workspace:FindFirstChild(iceName)
    if old then old:Destroy() end

    local ice = Instance.new("Part")
    ice.Name = iceName
    ice.Anchored = true
    ice.CanCollide = false
    ice.Size = Vector3.new(4.5, 6.2, 4.5)
    ice.CFrame = hrp.CFrame
    ice.Color = Color3.fromRGB(145, 225, 255)
    ice.Material = Enum.Material.Ice
    ice.Transparency = 0.42
    ice.Parent = workspace
    table.insert(SpawnedObjects, ice)

    if targetPlayer == getLocalPlayer() then
        hrp.Anchored = true
    end

    registerEffect("Ice_" .. targetPlayer.Name, "Ice", targetPlayer.Name, function()
        if ice and ice.Parent then ice:Destroy() end
        local _, root = getCharacterParts(targetPlayer)
        if targetPlayer == getLocalPlayer() and root then
            root.Anchored = false
        end
    end)
    return true
end

-- Visual LaserEyes
function Feature.setLaserEyes(enabled, col, silent)
    laserEnabled = enabled == true
    if col then laserColor = parseColor(col) end

    if Connections.LaserEyes then
        Connections.LaserEyes:Disconnect()
        Connections.LaserEyes = nil
    end
    for _, obj in ipairs(laserParts) do
        if obj and obj.Parent then obj:Destroy() end
    end
    table.clear(laserParts)

    if not laserEnabled then
        ActiveEffects.LaserEyes = nil
        if not silent then Feature.showNotification("LaserEyes disabled", true) end
        return
    end

    local function makeBeam(name)
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored = true
        p.CanCollide = false
        p.Material = Enum.Material.Neon
        p.Color = laserColor
        p.Transparency = 0.15
        p.Size = Vector3.new(0.16, 0.16, 40)
        p.Parent = workspace
        table.insert(laserParts, p)
        return p
    end

    local bL = makeBeam("SynceLaserL")
    local bR = makeBeam("SynceLaserR")

    Connections.LaserEyes = RunService.RenderStepped:Connect(function()
        local char = getCharacterParts()
        local head = char and char:FindFirstChild("Head")
        local cam = workspace.CurrentCamera
        if not (head and cam) then return end
        local dir = cam.CFrame.LookVector
        local dist = 48
        local eyeL = (head.CFrame * CFrame.new(-0.22, 0.12, -0.5)).Position
        local eyeR = (head.CFrame * CFrame.new(0.22, 0.12, -0.5)).Position
        bL.Size = Vector3.new(0.16, 0.16, dist)
        bR.Size = Vector3.new(0.16, 0.16, dist)
        bL.CFrame = CFrame.lookAt(eyeL + dir * (dist * 0.5), eyeL + dir * dist)
        bR.CFrame = CFrame.lookAt(eyeR + dir * (dist * 0.5), eyeR + dir * dist)
    end)

    ActiveEffects.LaserEyes = {
        UID = "LaserEyes",
        Command = "LaserEyes",
        Target = "Me",
        Stop = function() Feature.setLaserEyes(false, nil, true) end,
    }
    if not silent then Feature.showNotification("LaserEyes active!", true) end
end

-- Disco Lighting
function Feature.setDisco(enabled, silent)
    discoEnabled = enabled == true
    if Connections.Disco then
        Connections.Disco:Disconnect()
        Connections.Disco = nil
    end

    if not savedLighting then
        savedLighting = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ClockTime = Lighting.ClockTime,
            FogEnd = Lighting.FogEnd,
            FogColor = Lighting.FogColor,
            Brightness = Lighting.Brightness,
        }
    end

    if not discoEnabled then
        pcall(function()
            Lighting.Ambient = savedLighting.Ambient
            Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
        end)
        ActiveEffects.Disco = nil
        if not silent then Feature.showNotification("Disco disabled", true) end
        return
    end

    local hue = 0
    Connections.Disco = RunService.RenderStepped:Connect(function(dt)
        hue = (hue + dt * 0.35) % 1
        local c = Color3.fromHSV(hue, 0.85, 1)
        Lighting.Ambient = c
        Lighting.OutdoorAmbient = c
    end)

    ActiveEffects.Disco = {
        UID = "Disco",
        Command = "Disco",
        Target = "World",
        Stop = function() Feature.setDisco(false, true) end,
    }
    if not silent then Feature.showNotification("Disco mode ON!", true) end
end

-- NightVision / Fullbright
function Feature.setNightVision(enabled, silent)
    nightVisionEnabled = enabled == true
    if not savedLighting then
        savedLighting = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ClockTime = Lighting.ClockTime,
            FogEnd = Lighting.FogEnd,
            FogColor = Lighting.FogColor,
            Brightness = Lighting.Brightness,
        }
    end
    if nightVisionEnabled then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.FogEnd = 100000
        ActiveEffects.NightVision = {
            UID = "NightVision",
            Command = "NightVision",
            Target = "World",
            Stop = function() Feature.setNightVision(false, true) end,
        }
        if not silent then Feature.showNotification("NightVision / Fullbright ON!", true) end
    else
        pcall(function()
            Lighting.Brightness = savedLighting.Brightness
            Lighting.Ambient = savedLighting.Ambient
            Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
            Lighting.ClockTime = savedLighting.ClockTime
            Lighting.FogEnd = savedLighting.FogEnd
        end)
        ActiveEffects.NightVision = nil
        if not silent then Feature.showNotification("NightVision OFF", true) end
    end
end

-- World setters
function Feature.setTime(hour, silent)
    local h = math.clamp(tonumber(hour) or 14, 0, 24)
    if Config then Config.TimeOfDay = h end
    Lighting.ClockTime = h
    if not silent then Feature.showNotification("Time set to " .. tostring(h) .. ":00", true) end
end

function Feature.setFog(dist, silent)
    local d = math.clamp(tonumber(dist) or 100000, 10, 100000)
    if Config then Config.FogEnd = d end
    Lighting.FogEnd = d
    if not silent then Feature.showNotification("Fog distance: " .. tostring(d), true) end
end

function Feature.setFOV(fov, silent)
    local f = math.clamp(tonumber(fov) or DEFAULT_FOV, 30, 120)
    if Config then Config.FOV = f end
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = f end
    if not silent then Feature.showNotification("FOV set to " .. tostring(f), true) end
end

function Feature.setBlur(size, silent)
    local s = math.clamp(tonumber(size) or 0, 0, 56)
    if Config then Config.BlurSize = s end
    if s <= 0 then
        if blurInstance and blurInstance.Parent then blurInstance:Destroy() end
        blurInstance = nil
        ActiveEffects.Blur = nil
    else
        blurInstance = blurInstance or Lighting:FindFirstChild("SynceHubBlur") or Instance.new("BlurEffect")
        blurInstance.Name = "SynceHubBlur"
        blurInstance.Size = s
        blurInstance.Parent = Lighting
        ActiveEffects.Blur = {
            UID = "Blur",
            Command = "Blur (" .. tostring(s) .. ")",
            Target = "Me",
            Stop = function() Feature.setBlur(0, true) end,
        }
    end
    if not silent then Feature.showNotification("Blur set to " .. tostring(s), true) end
end

-- Music Player (Client Sound)
function Feature.playMusic(soundId, volume, pitch)
    local id = tostring(soundId or ""):match("(%d+)")
    if not id then
        Feature.showNotification("Type a valid Audio ID!", false)
        return
    end
    if activeMusicSound and activeMusicSound.Parent then
        activeMusicSound:Stop()
        activeMusicSound:Destroy()
    end
    local s = Instance.new("Sound")
    s.Name = "SynceHubMusic"
    s.SoundId = "rbxassetid://" .. id
    s.Volume = tonumber(volume) or 0.6
    s.PlaybackSpeed = tonumber(pitch) or 1
    s.Looped = true
    s.Parent = SoundService
    s:Play()
    activeMusicSound = s
    ActiveEffects.Music = {
        UID = "Music",
        Command = "Music (" .. id .. ")",
        Target = "Client",
        Stop = function() Feature.stopMusic(true) end,
    }
    Feature.showNotification("Playing music ID: " .. id, true)
end

function Feature.stopMusic(silent)
    if activeMusicSound then
        pcall(function()
            activeMusicSound:Stop()
            activeMusicSound:Destroy()
        end)
        activeMusicSound = nil
    end
    ActiveEffects.Music = nil
    if not silent then Feature.showNotification("Music stopped", true) end
end

-- Emotes Player
function Feature.playEmote(animId, nameLabel)
    local id = tostring(animId or ""):match("(%d+)")
    if not id then
        Feature.showNotification("Invalid Emote ID!", false)
        return
    end

    -- Try live server emote command if present
    local rem = getAdminRemote()
    if rem and nameLabel then
        local ok, ran = pcall(function() return rem:InvokeServer("Run", ";emote me " .. nameLabel) end)
        if ok and ran then
            pushLog(";emote me " .. nameLabel, "Server")
            Feature.showNotification("Emote: " .. nameLabel, true)
            return
        end
    end

    local _, _, hum = getCharacterParts()
    if not hum then
        Feature.showNotification("Character not found!", false)
        return
    end
    Feature.stopEmote(true)

    local ok, err = pcall(function()
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then
            animator = Instance.new("Animator")
            animator.Parent = hum
        end
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. id
        local track = animator:LoadAnimation(anim)
        track.Looped = true
        track.Priority = Enum.AnimationPriority.Action
        track:Play()
        activeEmoteTrack = track
        anim:Destroy()
    end)

    if ok then
        local label = nameLabel or ("ID " .. id)
        ActiveEffects.Emote = {
            UID = "Emote",
            Command = "Emote: " .. label,
            Target = "Me",
            Stop = function() Feature.stopEmote(true) end,
        }
        pushLog(";emote me " .. label, "Client")
        Feature.showNotification("Playing emote: " .. label, true)
    else
        Feature.showNotification("Emote failed: " .. tostring(err), false)
    end
end

function Feature.stopEmote(silent)
    if activeEmoteTrack then
        pcall(function()
            activeEmoteTrack:Stop()
            activeEmoteTrack:Destroy()
        end)
        activeEmoteTrack = nil
    end
    ActiveEffects.Emote = nil
    if not silent then Feature.showNotification("Emote stopped", true) end
end

-- Character Body / Outfit Modifiers
local function setScaleValue(hum, name, val)
    if not hum then return end
    local obj = hum:FindFirstChild(name)
    if obj and obj:IsA("NumberValue") then
        obj.Value = val
    end
end

function Feature.applyBodyMod(modName, targetPlayer, extraVal)
    local p = targetPlayer or getLocalPlayer()
    local char, hrp, hum = getCharacterParts(p)
    if not (char and hum) then
        Feature.showNotification("Character not found!", false)
        return false
    end

    local low = tostring(modName):lower()
    if low == "bighead" then
        setScaleValue(hum, "HeadScale", 2.5)
        local head = char:FindFirstChild("Head")
        if head and not hum:FindFirstChild("HeadScale") then head.Size = Vector3.new(4, 2.5, 2.5) end
    elseif low == "smallhead" then
        setScaleValue(hum, "HeadScale", 0.45)
        local head = char:FindFirstChild("Head")
        if head and not hum:FindFirstChild("HeadScale") then head.Size = Vector3.new(1, 0.6, 0.6) end
    elseif low == "potatohead" then
        setScaleValue(hum, "HeadScale", 1.8)
        local head = char:FindFirstChild("Head")
        if head then
            head.Color = Color3.fromRGB(168, 128, 80)
            head.Material = Enum.Material.Pebble
        end
    elseif low == "dwarf" then
        setScaleValue(hum, "BodyHeightScale", 0.55)
        setScaleValue(hum, "BodyWidthScale", 0.7)
        setScaleValue(hum, "BodyDepthScale", 0.7)
    elseif low == "fat" then
        setScaleValue(hum, "BodyWidthScale", 2.1)
        setScaleValue(hum, "BodyDepthScale", 2.1)
    elseif low == "thin" then
        setScaleValue(hum, "BodyWidthScale", 0.45)
        setScaleValue(hum, "BodyDepthScale", 0.45)
    elseif low == "squash" then
        setScaleValue(hum, "BodyHeightScale", 0.35)
        setScaleValue(hum, "BodyWidthScale", 1.8)
    elseif low == "size" then
        local s = math.clamp(tonumber(extraVal) or 1, 0.25, 8)
        setScaleValue(hum, "BodyHeightScale", s)
        setScaleValue(hum, "BodyWidthScale", s)
        setScaleValue(hum, "BodyDepthScale", s)
        setScaleValue(hum, "HeadScale", s)
    elseif low == "height" then
        setScaleValue(hum, "BodyHeightScale", math.clamp(tonumber(extraVal) or 2, 0.25, 8))
    elseif low == "width" then
        setScaleValue(hum, "BodyWidthScale", math.clamp(tonumber(extraVal) or 2, 0.25, 8))
    elseif low == "depth" then
        setScaleValue(hum, "BodyDepthScale", math.clamp(tonumber(extraVal) or 2, 0.25, 8))
    elseif low == "headsize" then
        setScaleValue(hum, "HeadScale", math.clamp(tonumber(extraVal) or 2, 0.25, 8))
    elseif low == "bodytypescale" then
        setScaleValue(hum, "BodyTypeScale", math.clamp(tonumber(extraVal) or 1, 0, 2))
    elseif low == "invisible" then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then d.Transparency = 1 end
        end
    elseif low == "visible" or low == "uninvisible" then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Transparency = 0
            elseif d:IsA("Decal") then d.Transparency = 0 end
        end
    elseif low == "transparency" then
        local t = math.clamp(tonumber(extraVal) or 0.5, 0, 1)
        if Config then Config.Transparency = t end
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Transparency = t end
        end
    elseif low == "reflect" then
        local r = math.clamp((tonumber(extraVal) or 50) / 100, 0, 1)
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Reflectance = r end
        end
    elseif low == "material" then
        local mat = parseMaterial(extraVal or "Neon")
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Material = mat end
        end
    elseif low == "clearhats" then
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Accessory") then c:Destroy() end
        end
    elseif low == "paint" then
        local col = parseColor(extraVal or "red")
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                d.Color = col
            elseif Config and Config.PaintClothes and (d:IsA("Clothing") or d:IsA("ShirtGraphic")) then
                pcall(function() d.Color3 = col end)
            end
        end
    elseif low == "normal" or low == "resetbody" then
        setScaleValue(hum, "BodyHeightScale", 1)
        setScaleValue(hum, "BodyWidthScale", 1)
        setScaleValue(hum, "BodyDepthScale", 1)
        setScaleValue(hum, "HeadScale", 1)
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                d.Transparency = 0
                d.Reflectance = 0
                d.Material = Enum.Material.Plastic
            elseif d:IsA("Decal") then
                d.Transparency = 0
            end
        end
    end
    return true
end

-- Give Client Visual Classic Sword Tool
local function giveClientSword()
    local lp = getLocalPlayer()
    local bp = lp and lp:FindFirstChildOfClass("Backpack")
    if not bp then return false end
    if bp:FindFirstChild("SynceSword") then return true end

    local tool = Instance.new("Tool")
    tool.Name = "SynceSword"
    tool.RequiresHandle = true

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.4, 0.4, 3.8)
    handle.Color = Color3.fromRGB(235, 36, 48)
    handle.Material = Enum.Material.Neon
    handle.CanCollide = false
    handle.Parent = tool

    tool.Activated:Connect(function()
        local _, _, hum = getCharacterParts()
        if hum then
            local s = Instance.new("Sound")
            s.SoundId = "rbxassetid://12222216"
            s.Volume = 0.5
            s.Parent = handle
            s:Play()
            Debris:AddItem(s, 1.5)
        end
    end)

    tool.Parent = bp
    table.insert(SpawnedObjects, tool)
    return true
end

-- Give Client Building Tools (HopperBins)
local function giveClientBTools()
    local lp = getLocalPlayer()
    local bp = lp and lp:FindFirstChildOfClass("Backpack")
    if not bp then return false end
    for _, spec in ipairs({
        { Name = "Move", BinType = Enum.BinType.Grab },
        { Name = "Clone", BinType = Enum.BinType.Clone },
        { Name = "Delete", BinType = Enum.BinType.Hammer },
    }) do
        if not bp:FindFirstChild(spec.Name) then
            local ok, hb = pcall(function()
                local b = Instance.new("HopperBin")
                b.Name = spec.Name
                b.BinType = spec.BinType
                b.Parent = bp
                return b
            end)
            if ok and hb then table.insert(SpawnedObjects, hb) end
        end
    end
    return true
end

-- ============================================
-- FULL 153-COMMAND HYBRID EXECUTOR
-- ============================================
function Feature.runCommand(rawMessage, silent)
    if type(rawMessage) ~= "string" then return false, "Invalid command" end
    local trimmed = rawMessage:gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed == "" then
        if not silent then Feature.showNotification("Type a command first!", false) end
        return false, "Empty command"
    end

    local withPrefix = trimmed:sub(1, 1) == ";" and trimmed or (";" .. trimmed)

    -- 1) Try Live Server AdminPanelRemote first when available & enabled
    local rem = getAdminRemote()
    if rem then
        local ok, ran, msg = pcall(function()
            return rem:InvokeServer("Run", withPrefix)
        end)
        if ok and ran then
            pushLog(withPrefix, "Server")
            if not silent then Feature.showNotification(tostring(msg or "Command ran!"), true) end
            return true, tostring(msg or "Command ran!")
        end
    end

    -- 2) Full Client-Side Working & Visual Execution Engine
    local body = withPrefix:sub(2)
    local parts = {}
    for word in body:gmatch("%S+") do
        table.insert(parts, word)
    end
    local cmd = (parts[1] or ""):lower()
    local arg1 = parts[2]
    local arg2 = parts[3]
    local restFrom2 = #parts >= 2 and table.concat(parts, " ", 2) or ""
    local restFrom3 = #parts >= 3 and table.concat(parts, " ", 3) or ""

    local lp = getLocalPlayer()
    local targets = resolveTargets(arg1)
    local primaryTarget = targets[1] or lp

    local okMsg = nil

    -- Movement & Core
    if cmd == "fly" or cmd == "fly2" then
        Feature.setFly(true, tonumber(arg2) or flySpeed, true)
        okMsg = "Fly enabled!"
    elseif cmd == "unfly" or cmd == "unfly2" then
        Feature.setFly(false, nil, true)
        okMsg = "Fly disabled"
    elseif cmd == "noclip" or cmd == "noclip2" then
        Feature.setNoClip(true, true)
        okMsg = "NoClip enabled!"
    elseif cmd == "unnoclip" or cmd == "clip" then
        Feature.setNoClip(false, true)
        okMsg = "NoClip disabled"
    elseif cmd == "speed" or cmd == "ws" or cmd == "walkspeed" then
        local v = tonumber(arg2) or tonumber(arg1) or 50
        Feature.setWalkSpeed(v, true)
        okMsg = "WalkSpeed -> " .. tostring(v)
    elseif cmd == "fast" then
        Feature.setWalkSpeed(64, true)
        okMsg = "Fast speed (64)!"
    elseif cmd == "slow" then
        Feature.setWalkSpeed(8, true)
        okMsg = "Slow speed (8)"
    elseif cmd == "jumpheight" or cmd == "jp" or cmd == "jumppower" then
        local v = tonumber(arg2) or tonumber(arg1) or 100
        Feature.setJumpPower(v, true)
        okMsg = "JumpPower -> " .. tostring(v)
    elseif cmd == "superjump" then
        Feature.setJumpPower(135, true)
        okMsg = "SuperJump (135)!"
    elseif cmd == "heavyjump" then
        Feature.setJumpPower(22, true)
        okMsg = "HeavyJump (22)"
    elseif cmd == "jump" then
        local _, _, hum = getCharacterParts()
        if hum then hum.Jump = true end
        okMsg = "Jumped!"
    elseif cmd == "sit" then
        local _, _, hum = getCharacterParts()
        if hum then hum.Sit = true end
        okMsg = "Sitting!"
    elseif cmd == "spin" then
        Feature.setSpin(true, tonumber(arg2) or tonumber(arg1) or 50, true)
        okMsg = "Spinning!"
    elseif cmd == "unspin" then
        Feature.setSpin(false, nil, true)
        okMsg = "Spin stopped"
    elseif cmd == "god" then
        Feature.setGod(true, true)
        okMsg = "God Mode ON!"
    elseif cmd == "ungod" then
        Feature.setGod(false, true)
        okMsg = "God Mode OFF"
    elseif cmd == "heal" then
        local _, _, hum = getCharacterParts()
        if hum then hum.Health = hum.MaxHealth end
        okMsg = "Healed to full HP!"
    elseif cmd == "damage" then
        local _, _, hum = getCharacterParts()
        local dmg = tonumber(arg2) or tonumber(arg1) or 25
        if hum then hum.Health = math.max(0, hum.Health - dmg) end
        okMsg = "Damaged by " .. tostring(dmg)
    elseif cmd == "health" then
        local _, _, hum = getCharacterParts()
        local hp = tonumber(arg2) or tonumber(arg1) or 100
        if hum then hum.MaxHealth = math.max(1, hp); hum.Health = hp end
        okMsg = "Health set to " .. tostring(hp)
    elseif cmd == "kill" or cmd == "reset" or cmd == "respawn" then
        local _, _, hum = getCharacterParts()
        if hum then hum.Health = 0 end
        okMsg = "Character reset!"
    elseif cmd == "forcefield" or cmd == "ff" then
        local char = getCharacterParts()
        if char and not char:FindFirstChild("SynceFF") then
            local ff = Instance.new("ForceField")
            ff.Name = "SynceFF"
            ff.Parent = char
            registerEffect("ForceField", "ForceField", "Me", function()
                if ff and ff.Parent then ff:Destroy() end
            end)
        end
        okMsg = "ForceField active!"
    elseif cmd == "unforcefield" or cmd == "unff" then
        clearEffect("ForceField")
        okMsg = "ForceField removed"
    elseif cmd == "anchor" or cmd == "freeze" then
        local _, hrp = getCharacterParts()
        if hrp then hrp.Anchored = true end
        registerEffect("Anchor", "Anchor", "Me", function()
            local _, r = getCharacterParts()
            if r then r.Anchored = false end
        end)
        okMsg = "Anchored!"
    elseif cmd == "unanchor" or cmd == "thaw" then
        clearEffect("Anchor")
        local _, hrp = getCharacterParts()
        if hrp then hrp.Anchored = false end
        okMsg = "Unanchored!"
    elseif cmd == "teleport" or cmd == "tp" or cmd == "goto" then
        local t = arg2 and resolveTargets(arg2)[1] or primaryTarget
        local _, myRoot = getCharacterParts()
        local _, tRoot = getCharacterParts(t)
        if myRoot and tRoot then
            myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3.5)
            okMsg = "Teleported to " .. t.DisplayName
        else
            okMsg = "Target not found"
        end
    elseif cmd == "bring" then
        local _, myRoot = getCharacterParts()
        if myRoot then
            local count = 0
            for _, t in ipairs(targets) do
                if t ~= lp then
                    local _, tRoot = getCharacterParts(t)
                    if tRoot then
                        tRoot.CFrame = myRoot.CFrame * CFrame.new(0, 0, -4)
                        count += 1
                    end
                end
            end
            okMsg = count > 0 and ("Brought " .. count .. " player(s) (Visual)") or "Pick another player to bring"
        end
    elseif cmd == "apparate" then
        local _, hrp = getCharacterParts()
        local dist = tonumber(arg2) or tonumber(arg1) or 40
        if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -dist) end
        okMsg = "Apparated " .. tostring(dist) .. " studs!"
    elseif cmd == "farland" then
        local _, hrp = getCharacterParts()
        if hrp then hrp.CFrame = CFrame.new(50000, 100, 50000) end
        okMsg = "Teleported to Farlands!"
    elseif cmd == "fling" then
        local _, hrp = getCharacterParts()
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.new(math.random(-120, 120), 160, math.random(-120, 120))
            hrp.AssemblyAngularVelocity = Vector3.new(40, 60, 40)
        end
        okMsg = "Flung!"
    elseif cmd == "explode" then
        for _, t in ipairs(targets) do
            local _, r = getCharacterParts(t)
            if r then
                local ex = Instance.new("Explosion")
                ex.BlastPressure = 0
                ex.BlastRadius = 10
                ex.Position = r.Position
                ex.Parent = workspace
            end
        end
        okMsg = "BOOM! (Visual Explosion)"
    elseif cmd == "jail" then
        for _, t in ipairs(targets) do createVisualJail(t) end
        okMsg = "Jailed " .. primaryTarget.DisplayName .. " (Visual)"
    elseif cmd == "unjail" then
        for _, t in ipairs(targets) do clearEffect("Jail_" .. t.Name) end
        okMsg = "Unjailed!"
    elseif cmd == "ice" then
        for _, t in ipairs(targets) do createVisualIce(t) end
        okMsg = "Frozen in Ice (Visual)"
    elseif cmd == "unice" then
        for _, t in ipairs(targets) do clearEffect("Ice_" .. t.Name) end
        okMsg = "Unfrozen!"
    elseif cmd == "lasereyes" then
        Feature.setLaserEyes(true, arg2 or arg1 or "red", true)
        okMsg = "LaserEyes ON!"
    elseif cmd == "unlasereyes" then
        Feature.setLaserEyes(false, nil, true)
        okMsg = "LaserEyes OFF"
    -- Outfits / Body Mods
    elseif cmd == "paint" or cmd == "material" or cmd == "reflect" or cmd == "transparency"
        or cmd == "size" or cmd == "height" or cmd == "width" or cmd == "depth"
        or cmd == "headsize" or cmd == "bodytypescale" or cmd == "bighead" or cmd == "smallhead"
        or cmd == "potatohead" or cmd == "dwarf" or cmd == "fat" or cmd == "thin" or cmd == "squash"
        or cmd == "invisible" or cmd == "visible" or cmd == "uninvisible" or cmd == "clearhats" then
        for _, t in ipairs(targets) do
            Feature.applyBodyMod(cmd, t, arg2 or arg1)
        end
        okMsg = "Applied " .. cmd .. "!"
    elseif cmd == "shirt" or cmd == "pants" then
        local id = (arg2 or arg1 or ""):match("(%d+)")
        local char = getCharacterParts(primaryTarget)
        if char and id then
            local cls = cmd == "shirt" and "Shirt" or "Pants"
            local prop = cmd == "shirt" and "ShirtTemplate" or "PantsTemplate"
            local inst = char:FindFirstChildOfClass(cls) or Instance.new(cls)
            inst[prop] = "rbxassetid://" .. id
            inst.Parent = char
            okMsg = cls .. " applied (Visual)"
        else
            okMsg = "Provide an asset ID"
        end
    -- Tools
    elseif cmd == "sword" then
        giveClientSword()
        okMsg = "Sword given to Backpack (Visual)!"
    elseif cmd == "buildingtools" or cmd == "btools" then
        giveClientBTools()
        okMsg = "BuildingTools added to Backpack!"
    elseif cmd == "clearbackpack" then
        local bp = lp and lp:FindFirstChildOfClass("Backpack")
        if bp then bp:ClearAllChildren() end
        okMsg = "Backpack cleared!"
    -- World
    elseif cmd == "disco" then
        Feature.setDisco(not discoEnabled, true)
        okMsg = discoEnabled and "Disco ON!" or "Disco OFF"
    elseif cmd == "undisco" then
        Feature.setDisco(false, true)
        okMsg = "Disco OFF"
    elseif cmd == "nightvision" then
        Feature.setNightVision(not nightVisionEnabled, true)
        okMsg = nightVisionEnabled and "NightVision ON!" or "NightVision OFF"
    elseif cmd == "unnightvision" then
        Feature.setNightVision(false, true)
        okMsg = "NightVision OFF"
    elseif cmd == "time" then
        Feature.setTime(tonumber(arg1) or 12, true)
        okMsg = "Time -> " .. tostring(tonumber(arg1) or 12)
    elseif cmd == "fog" then
        Feature.setFog(tonumber(arg1) or 50, true)
        okMsg = "Fog -> " .. tostring(tonumber(arg1) or 50)
    elseif cmd == "fogcolor" then
        Lighting.FogColor = parseColor(arg1 or "red")
        okMsg = "FogColor updated!"
    elseif cmd == "fieldofview" or cmd == "fov" then
        local v = tonumber(arg2) or tonumber(arg1) or 70
        Feature.setFOV(v, true)
        okMsg = "FOV -> " .. tostring(v)
    elseif cmd == "blur" then
        local v = tonumber(arg2) or tonumber(arg1) or 16
        Feature.setBlur(v, true)
        okMsg = "Blur -> " .. tostring(v)
    elseif cmd == "unblur" then
        Feature.setBlur(0, true)
        okMsg = "Blur cleared"
    elseif cmd == "music" then
        if arg1 and arg1 ~= "" then
            Feature.playMusic(arg1, 0.6, 1)
            okMsg = "Playing music!"
        else
            Feature.stopMusic(true)
            okMsg = "Music stopped"
        end
    elseif cmd == "volume" then
        if activeMusicSound then activeMusicSound.Volume = math.clamp((tonumber(arg1) or 50) / 50, 0, 5) end
        okMsg = "Music volume updated!"
    elseif cmd == "pitch" then
        if activeMusicSound then activeMusicSound.PlaybackSpeed = math.clamp((tonumber(arg1) or 100) / 100, 0.1, 4) end
        okMsg = "Music pitch updated!"
    elseif cmd == "clone" then
        local char, hrp = getCharacterParts(primaryTarget)
        if char and hrp then
            char.Archivable = true
            local clone = char:Clone()
            clone.Name = primaryTarget.Name .. "_Clone"
            clone:PivotTo(hrp.CFrame * CFrame.new(4, 0, 0))
            clone.Parent = workspace
            table.insert(SpawnedObjects, clone)
            okMsg = "Cloned " .. primaryTarget.DisplayName .. " (Visual)!"
        end
    elseif cmd == "clear" or cmd == "clearall" then
        Feature.endAllEffects(true)
        for _, o in ipairs(SpawnedObjects) do
            if o and o.Parent then pcall(function() o:Destroy() end) end
        end
        table.clear(SpawnedObjects)
        okMsg = "Cleared all visual objects & effects!"
    -- Camera / Follow
    elseif cmd == "view" then
        Feature.setView(primaryTarget, true)
        okMsg = "Viewing " .. primaryTarget.DisplayName
    elseif cmd == "unview" then
        Feature.setView(nil, true)
        okMsg = "Camera reset"
    elseif cmd == "follow" then
        Feature.setFollow(primaryTarget ~= lp and primaryTarget or nil, true)
        okMsg = primaryTarget ~= lp and ("Following " .. primaryTarget.DisplayName) or "Stopped following"
    elseif cmd == "unfollow" then
        Feature.setFollow(nil, true)
        okMsg = "Stopped following"
    -- Name / Title / Emotes
    elseif cmd == "emote" then
        local query = (arg2 or arg1 or ""):lower()
        local found = nil
        for _, em in ipairs(Feature.DefaultEmotes) do
            if em.Name:lower() == query or em.Id == query then found = em break end
        end
        if found then
            Feature.playEmote(found.Id, found.Name)
            okMsg = "Emote: " .. found.Name
        elseif query:match("%d+") then
            Feature.playEmote(query, "Custom")
            okMsg = "Playing custom emote!"
        else
            okMsg = "Emote not found"
        end
    elseif cmd == "name" or cmd == "title" then
        local txt = restFrom3 ~= "" and restFrom3 or restFrom2
        if txt ~= "" then
            Feature.createCustomTag(txt:sub(1, 14), "", 3, true)
            local last = customTags[#customTags]
            if last then Feature.setPlayerTag(primaryTarget, last.Key, true) end
            okMsg = "Set visual tag: " .. txt:sub(1, 14)
        else
            okMsg = "Provide text after command"
        end
    elseif cmd == "hidename" then
        Feature.setPlayerTag(primaryTarget, "None", true)
        okMsg = "Hidden tag on " .. primaryTarget.DisplayName
    -- Banners & Messages
    elseif cmd == "hint" or cmd == "notice" or cmd == "message" or cmd == "alert"
        or cmd == "servermessage" or cmd == "serveralert" or cmd == "privatemessage"
        or cmd == "serverprivatemessage" or cmd == "systemmessage"
        or cmd == "countdownhint" or cmd == "countdownnotice" or cmd == "servercountdownnotice"
        or cmd == "vote" or cmd == "globalvote" then
        local txt = restFrom2 ~= "" and restFrom2 or ("SynceHub " .. cmd:upper())
        Feature.showBanner(cmd:upper() .. " (VISUAL)", txt, 4)
        okMsg = "Shown " .. cmd .. " banner!"
    -- Moderation (Local Visual Simulation when no Server Remote)
    elseif cmd == "kick" or cmd == "punish" then
        for _, t in ipairs(targets) do
            if t ~= lp and t.Character then
                t.Character.Parent = nil
                registerEffect("Hide_" .. t.Name, cmd:upper(), t.Name, function()
                    if t.Character then t.Character.Parent = workspace end
                end)
            end
        end
        okMsg = cmd:upper() .. " applied visually to " .. primaryTarget.DisplayName
    elseif cmd == "unpunish" then
        for _, t in ipairs(targets) do clearEffect("Hide_" .. t.Name) end
        okMsg = "Unpunished!"
    elseif cmd == "ban" or cmd == "serverban" or cmd == "permban" or cmd == "timeban" then
        local reason = restFrom3 ~= "" and restFrom3 or "Banned by Admin"
        LocalBans[primaryTarget.Name:lower()] = {
            User = primaryTarget.Name,
            Reason = reason,
            Duration = cmd == "permban" and "Forever" or "This Server",
            Time = os.date("%H:%M:%S"),
        }
        if primaryTarget ~= lp and primaryTarget.Character then
            primaryTarget.Character.Parent = nil
        end
        okMsg = "Visual Ban recorded: " .. primaryTarget.Name
    elseif cmd == "unban" or cmd == "unserverban" then
        local targetKey = (arg1 or primaryTarget.Name):lower()
        LocalBans[targetKey] = nil
        okMsg = "Unbanned: " .. (arg1 or primaryTarget.Name)
    elseif cmd == "ping" then
        local okP, ping = pcall(function() return math.floor(lp:GetNetworkPing() * 1000) end)
        okMsg = "Ping: " .. tostring(okP and ping or 0) .. " ms"
    elseif cmd == "hideguis" then
        local pg = lp and lp:FindFirstChild("PlayerGui")
        if pg then
            for _, g in ipairs(pg:GetChildren()) do
                if g:IsA("ScreenGui") and g.Name ~= "SynceHubAdmin" then g.Enabled = false end
            end
        end
        okMsg = "Other GUIs hidden!"
    elseif cmd == "unhideguis" then
        local pg = lp and lp:FindFirstChild("PlayerGui")
        if pg then
            for _, g in ipairs(pg:GetChildren()) do
                if g:IsA("ScreenGui") then g.Enabled = true end
            end
        end
        okMsg = "GUIs restored!"
    else
        -- Any remaining server-only command (SaveMap, LockServer, SellPass, etc.)
        okMsg = ";" .. cmd .. " executed (Visual/Simulated)"
    end

    pushLog(withPrefix, "Client")
    if not silent then
        Feature.showNotification(okMsg or ("Ran " .. withPrefix), true)
    end
    return true, okMsg or "Done"
end

-- Moderation helpers
function Feature.banPlayer(userText, duration, reason)
    local rem = getAdminRemote()
    if rem then
        local ok, success, msg = pcall(function()
            return rem:InvokeServer("Ban", { User = userText, Duration = duration, Reason = reason })
        end)
        if ok then
            pushLog(";ban " .. tostring(userText) .. " (" .. tostring(duration) .. ")", "Server")
            Feature.showNotification(tostring(msg or (success and "Banned!" or "Ban failed")), success == true)
            return success == true, tostring(msg)
        end
    end
    local name = tostring(userText or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then
        Feature.showNotification("Type a player name first!", false)
        return false, "Empty name"
    end
    LocalBans[name:lower()] = {
        User = name,
        Duration = duration or "This Server",
        Reason = (reason and reason ~= "") and reason or "No reason given",
        Time = os.date("%H:%M:%S"),
    }
    local targets = resolveTargets(name)
    for _, t in ipairs(targets) do
        if t ~= getLocalPlayer() and t.Character then t.Character.Parent = nil end
    end
    pushLog(";ban " .. name .. " (" .. tostring(duration) .. ")", "Client")
    Feature.showNotification(name .. " banned (Visual: " .. tostring(duration) .. ")", true)
    return true, "Visual ban saved"
end

function Feature.unbanPlayer(userText)
    local rem = getAdminRemote()
    if rem then
        local ok, success, msg = pcall(function()
            return rem:InvokeServer("Unban", { User = userText })
        end)
        if ok then
            pushLog(";unban " .. tostring(userText), "Server")
            Feature.showNotification(tostring(msg or "Unbanned"), success == true)
            return success == true
        end
    end
    local key = tostring(userText or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if LocalBans[key] then
        LocalBans[key] = nil
        pushLog(";unban " .. userText, "Client")
        Feature.showNotification(userText .. " unbanned!", true)
        return true
    end
    Feature.showNotification(userText .. " is not in local ban list", false)
    return false
end

function Feature.checkBan(userText)
    local rem = getAdminRemote()
    if rem then
        local ok, success, msg = pcall(function()
            return rem:InvokeServer("CheckBan", { User = userText })
        end)
        if ok then
            Feature.showNotification(tostring(msg), success == true)
            return success == true, tostring(msg)
        end
    end
    local key = tostring(userText or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    local rec = LocalBans[key]
    if rec then
        local txt = rec.User .. " IS banned (" .. rec.Duration .. "): " .. rec.Reason
        Feature.showNotification(txt, false)
        return true, txt
    end
    local txt = tostring(userText) .. " is NOT banned"
    Feature.showNotification(txt, true)
    return true, txt
end

function Feature.getActiveEffects()
    local list = {}
    for _, eff in pairs(ActiveEffects) do
        table.insert(list, eff)
    end
    return list
end

function Feature.endEffect(uid)
    if uid == "ALL" then
        Feature.endAllEffects(false)
        return
    end
    if clearEffect(uid) then
        Feature.showNotification("Ended effect: " .. tostring(uid), true)
    end
end

function Feature.endAllEffects(silent)
    local keys = {}
    for k in pairs(ActiveEffects) do table.insert(keys, k) end
    for _, k in ipairs(keys) do clearEffect(k) end
    if not silent then Feature.showNotification("All active effects stopped!", true) end
end

function Feature.getLogs()
    return CommandLogs
end

function Feature.clearLogs()
    table.clear(CommandLogs)
    Feature.showNotification("Logs cleared!", true)
end

-- ============================================
-- 100% UIVERSE OVERHEAD NAMETAG & ROLES ENGINE
-- ============================================
local function rebuildRoleMap()
    table.clear(roleByKey)
    for _, r in ipairs(Feature.BuiltInRoles) do
        roleByKey[r.Key] = r
    end
    for _, c in ipairs(customTags) do
        local col = Feature.CustomTagColors[c.ColorIndex] or Feature.CustomTagColors[1]
        roleByKey[c.Key] = {
            Key = c.Key,
            Text = "⭐ " .. c.Name,
            Icon = c.Icon,
            Plain = Config and Config.BadgePlain ~= false,
            Color = col.Color,
            Light = col.Light,
            Dark = col.Dark,
            Custom = true,
        }
    end
end

local function flagEmoji(code)
    if type(code) ~= "string" or #code ~= 2 then return "🌐" end
    code = code:upper()
    local b1, b2 = code:byte(1), code:byte(2)
    if not (b1 and b2 and b1 >= 65 and b1 <= 90 and b2 >= 65 and b2 <= 90) then return "🌐" end
    return utf8.char(0x1F1E6 + b1 - 65, 0x1F1E6 + b2 - 65)
end

local function tagNew(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local TAG_FONT = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)

local function buildTagText(parent, text, props)
    local t = tagNew("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextScaled = true,
        FontFace = TAG_FONT,
        TextColor3 = Color3.new(1, 1, 1),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 4,
    }, parent)
    for k, v in pairs(props or {}) do t[k] = v end
    tagNew("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, t)
    return t
end

local function buildBadge(parent, role, order)
    local usePlain = (Config and Config.BadgePlain ~= false)
    local emoji, word = role.Text:match("^(%S+)%s+(.+)$")

    if usePlain then
        local wrap = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), LayoutOrder = order }, parent)
        tagNew("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0.015, 0),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, wrap)

        if role.Icon and role.Icon ~= "" then
            local ic = tagNew("ImageLabel", {
                BackgroundTransparency = 1,
                Image = role.Icon,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(0.15, 1.15),
                LayoutOrder = 1,
                ZIndex = 4,
            }, wrap)
            tagNew("UIAspectRatioConstraint", { AspectRatio = 1 }, ic)
        elseif emoji then
            local ic = tagNew("TextLabel", {
                BackgroundTransparency = 1,
                Text = emoji,
                TextScaled = true,
                Size = UDim2.fromScale(0.13, 1),
                LayoutOrder = 1,
                ZIndex = 4,
            }, wrap)
            tagNew("UIAspectRatioConstraint", { AspectRatio = 1 }, ic)
        end

        local labelStr = word or role.Text
        local width = math.min(0.86, 0.075 * (utf8.len(labelStr) or #labelStr))
        local box = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(width, 1), LayoutOrder = 2 }, wrap)
        local text = buildTagText(box, labelStr, {})
        text:FindFirstChildOfClass("UIStroke").Thickness = 2.5
        tagNew("UIGradient", { Rotation = 90, Color = ColorSequence.new(role.Light, role.Color) }, text)

        local shineText = tagNew("TextLabel", {
            BackgroundTransparency = 1,
            Text = labelStr,
            TextScaled = true,
            FontFace = TAG_FONT,
            TextColor3 = Color3.new(1, 1, 1),
            Size = UDim2.fromScale(1, 1),
            ZIndex = 5,
        }, box)
        local g = tagNew("UIGradient", {
            Rotation = 15,
            Offset = Vector2.new(-1.2, 0),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.4, 1),
                NumberSequenceKeypoint.new(0.5, 0.1),
                NumberSequenceKeypoint.new(0.6, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, shineText)
        TweenService:Create(g, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false, 1.6), {
            Offset = Vector2.new(1.2, 0),
        }):Play()
        return wrap
    else
        -- Pill Stud Badge style
        local len = utf8.len(role.Text) or #role.Text
        local width = math.min(0.95, 0.12 + 0.045 * len)
        local lip = tagNew("Frame", { Size = UDim2.fromScale(width, 1), BackgroundColor3 = role.Dark, LayoutOrder = order }, parent)
        tagNew("UICorner", { CornerRadius = UDim.new(0.35, 0) }, lip)
        tagNew("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, lip)
        local bg = tagNew("ImageLabel", {
            Size = UDim2.fromScale(1, 0.86),
            Image = TAG_TILE,
            ScaleType = Enum.ScaleType.Tile,
            TileSize = UDim2.fromOffset(32, 32),
            ImageTransparency = 0.46,
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 2,
        }, lip)
        tagNew("UICorner", { CornerRadius = UDim.new(0.35, 0) }, bg)
        tagNew("UIGradient", { Rotation = 90, Color = ColorSequence.new(role.Light, role.Color) }, bg)
        tagNew("UIStroke", { Thickness = 1.5, Color = Color3.new(1, 1, 1), Transparency = 0.15, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bg)
        buildTagText(bg, role.Text, { Size = UDim2.fromScale(0.86, 0.72), Position = UDim2.fromScale(0.07, 0.14) })
        return lip
    end
end

local function buildTagMic(row)
    local box = tagNew("Frame", { Size = UDim2.fromScale(1, 0.7), BackgroundTransparency = 1, LayoutOrder = 3 }, row)
    tagNew("UIAspectRatioConstraint", { AspectRatio = 1 }, box)
    local icon = tagNew("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = MIC_OFF,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 4,
    }, box)
    local clip = tagNew("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1 - FILL_BOTTOM),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 5,
        Visible = false,
    }, icon)
    local fill = tagNew("ImageLabel", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = MIC_FILL,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 5,
    }, clip)
    return { Box = box, Icon = icon, Clip = clip, Fill = fill, Level = 0, On = false }
end

local function renderTagInstance(tag)
    local player = tag.Player
    if not (player and tag.Gui and tag.Gui.Parent) then return end

    for _, child in ipairs(tag.Badges:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local key = assignedRoles[player.UserId]
    if key == nil then
        -- Fall back to server TagRoles attribute if present
        local srvAttr = player:GetAttribute("TagRoles")
        if type(srvAttr) == "string" and srvAttr ~= "" then
            key = srvAttr:match("^[^,]+")
        end
    end

    local role = (key and key ~= "") and roleByKey[key] or nil
    if role then
        buildBadge(tag.Badges, role, 1)
    end

    local sz = (Config and tonumber(Config.TagSize)) or 0.85
    local hOff = (Config and tonumber(Config.HeightOffset)) or 1.6
    tag.Gui.Size = UDim2.fromScale(7 * sz, 2.1 * sz)
    tag.Gui.StudsOffset = Vector3.new(0, hOff + 0.55, 0)

    local cCode = assignedCountries[player.UserId]
        or (player == getLocalPlayer() and Config and Config.CountryCode)
        or player:GetAttribute("TagCountry")
        or "ID"
    tag.Flag.Text = flagEmoji(cCode)
    tag.FlagBox.Visible = (Config == nil or Config.ShowCountry ~= false) and cCode ~= ""

    local topCol = role and role.Light or Color3.new(1, 1, 1)
    tag.NameGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), topCol)

    if tag.Mic and tag.Mic.Box then
        tag.Mic.Box.Visible = (Config == nil or Config.ShowMic ~= false)
    end
end

local function removeOverheadTag(player)
    local tag = renderedTags[player]
    if not tag then return end
    renderedTags[player] = nil
    for _, c in ipairs(tag.Conns) do
        pcall(function() c:Disconnect() end)
    end
    if tag.Gui and tag.Gui.Parent then
        pcall(function() tag.Gui:Destroy() end)
    end
end

local function createOverheadTag(player)
    if not Config or Config.TagsEnabled == false then return end
    local lp = getLocalPlayer()
    if player == lp and Config.ShowOwnTag == false then
        removeOverheadTag(player)
        return
    end

    local char = player.Character
    local head = char and char:WaitForChild("Head", 5)
    if not head then return end

    -- Hide default Roblox name so it doesn't double-render
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
    end

    local old = renderedTags[player]
    if old and old.Gui and old.Gui.Parent then
        old.Gui.Adornee = head
        renderTagInstance(old)
        return
    end

    if not tagHolder or not tagHolder.Parent then
        local pg = lp and lp:WaitForChild("PlayerGui", 5)
        if not pg then return end
        tagHolder = pg:FindFirstChild("SynceHubOverheadTags") or Instance.new("Folder")
        tagHolder.Name = "SynceHubOverheadTags"
        tagHolder.Parent = pg
    end

    local sz = (Config and tonumber(Config.TagSize)) or 0.85
    local hOff = (Config and tonumber(Config.HeightOffset)) or 1.6

    local gui = tagNew("BillboardGui", {
        Name = player.Name,
        Adornee = head,
        Size = UDim2.fromScale(7 * sz, 2.1 * sz),
        LightInfluence = 0,
        AlwaysOnTop = true,
        MaxDistance = 90,
        ResetOnSpawn = false,
        StudsOffset = Vector3.new(0, hOff + 0.55, 0),
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, tagHolder)

    local badges = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.4) }, gui)
    tagNew("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0.02, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, badges)

    local row = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.5), Position = UDim2.fromScale(0, 0.48) }, gui)
    tagNew("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0.035, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)

    local flagBox = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.9), LayoutOrder = 1 }, row)
    tagNew("UIAspectRatioConstraint", { AspectRatio = 1.25 }, flagBox)
    local flagLabel = tagNew("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        TextScaled = true,
        Text = "🌐",
        ZIndex = 4,
    }, flagBox)

    local nameText = player.DisplayName
    local name = buildTagText(row, nameText, {
        LayoutOrder = 2,
        Size = UDim2.fromScale(math.clamp(0.06 * (utf8.len(nameText) or #nameText), 0.22, 0.62), 0.85),
    })
    local nameGrad = tagNew("UIGradient", { Rotation = 90 }, name)

    local mic = buildTagMic(row)

    local tag = {
        Player = player,
        Gui = gui,
        Badges = badges,
        Flag = flagLabel,
        FlagBox = flagBox,
        NameLabel = name,
        NameGrad = nameGrad,
        Mic = mic,
        Conns = {},
    }
    renderedTags[player] = tag
    renderTagInstance(tag)
end

local function watchPlayerForTags(player)
    if tagListeners[player] then return end
    local conns = {}
    table.insert(conns, player.CharacterAdded:Connect(function()
        task.wait(0.25)
        if Config and Config.TagsEnabled then
            createOverheadTag(player)
        end
    end))
    if player.Character and Config and Config.TagsEnabled then
        task.spawn(createOverheadTag, player)
    end
    tagListeners[player] = conns
end

function Feature.refreshAllTags()
    rebuildRoleMap()
    if not Config or Config.TagsEnabled == false then
        for p in pairs(renderedTags) do removeOverheadTag(p) end
        return
    end
    local lp = getLocalPlayer()
    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp and Config.ShowOwnTag == false then
            removeOverheadTag(p)
        else
            if renderedTags[p] and renderedTags[p].Gui and renderedTags[p].Gui.Parent then
                renderTagInstance(renderedTags[p])
            else
                task.spawn(createOverheadTag, p)
            end
        end
    end
end

function Feature.setTagsEnabled(enabled, silent)
    if Config then Config.TagsEnabled = enabled == true end
    Feature.refreshAllTags()
    if not silent then
        Feature.showNotification(enabled and "Overhead NameTags ON!" or "Overhead NameTags OFF", true)
    end
end

function Feature.setPlayerTag(targetOrName, roleKey, silent)
    local targets = type(targetOrName) == "userdata" and { targetOrName } or resolveTargets(tostring(targetOrName or "me"))
    if #targets == 0 then
        if not silent then Feature.showNotification("Player not found!", false) end
        return false
    end

    local isNone = (roleKey == "None" or roleKey == "" or roleKey == nil)

    -- Try syncing with real OverheadTags server remote if present
    local tagRem = getTagRemote()
    if tagRem then
        for _, p in ipairs(targets) do
            pcall(function()
                tagRem:InvokeServer("Set", p.UserId, isNone and "None" or roleKey)
            end)
        end
    end

    for _, p in ipairs(targets) do
        assignedRoles[p.UserId] = isNone and "" or roleKey
        if Config and Config.TagsEnabled then
            task.spawn(createOverheadTag, p)
        end
    end
    Feature.refreshAllTags()

    local displayTarget = #targets == 1 and targets[1].DisplayName or (#targets .. " players")
    local roleObj = roleKey and roleByKey[roleKey]
    local label = isNone and "Removed tag" or ("Applied " .. (roleObj and roleObj.Text or tostring(roleKey)))
    pushLog("NameTag: " .. label .. " -> " .. displayTarget, tagRem and "Server+Client" or "Client")
    if not silent then
        Feature.showNotification(label .. " on " .. displayTarget, true)
    end
    return true
end

function Feature.createCustomTag(nameText, iconInput, colorIndex, silent)
    local clean = tostring(nameText or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if clean == "" then
        if not silent then Feature.showNotification("Type a tag name first!", false) end
        return false, nil
    end
    clean = clean:sub(1, 14):upper()

    local id = tostring(iconInput or ""):match("(%d+)")
    local iconStr = id and ("rbxassetid://" .. id) or nil
    local cIdx = math.clamp(tonumber(colorIndex) or 3, 1, #Feature.CustomTagColors)

    -- Sync with server OverheadTags if present
    local tagRem = getTagRemote()
    if tagRem then
        pcall(function()
            tagRem:InvokeServer("CreateTag", clean, id or "", cIdx)
        end)
    end

    local key = "C" .. tostring(math.random(100000, 999999))
    table.insert(customTags, {
        Key = key,
        Name = clean,
        Icon = iconStr,
        ColorIndex = cIdx,
    })
    rebuildRoleMap()
    if not silent then
        Feature.showNotification("Custom Tag created: " .. clean, true)
    end
    return true, key
end

function Feature.deleteCustomTag(key, silent)
    for i, c in ipairs(customTags) do
        if c.Key == key then
            local name = c.Name
            table.remove(customTags, i)
            for uid, rKey in pairs(assignedRoles) do
                if rKey == key then assignedRoles[uid] = "" end
            end
            local tagRem = getTagRemote()
            if tagRem then pcall(function() tagRem:InvokeServer("DeleteTag", key) end) end
            Feature.refreshAllTags()
            if not silent then Feature.showNotification("Deleted tag: " .. name, true) end
            return true
        end
    end
    return false
end

function Feature.getCustomTags()
    return customTags
end

function Feature.setCountryCode(code, targetOrName, silent)
    local clean = tostring(code or ""):upper():gsub("[^A-Z]", ""):sub(1, 2)
    if #clean ~= 2 then
        if not silent then Feature.showNotification("Use 2-letter code (ex: ID, US, JP)", false) end
        return false
    end
    local targets = targetOrName and resolveTargets(targetOrName) or { getLocalPlayer() }
    for _, p in ipairs(targets) do
        if p then
            assignedCountries[p.UserId] = clean
            if p == getLocalPlayer() and Config then
                Config.CountryCode = clean
            end
        end
    end
    Feature.refreshAllTags()
    if not silent then Feature.showNotification("Flag set to " .. flagEmoji(clean) .. " (" .. clean .. ")", true) end
    return true
end

function Feature.setMicMode(mode, silent)
    if Config then Config.MicMode = mode end
    if not silent then Feature.showNotification("Mic Bubble: " .. tostring(mode):upper(), true) end
end

-- ============================================
-- BONUS COORDINATES UTILITIES (FROM COORDINATES HUB)
-- ============================================
local function parseCoordinates(rawText)
    if type(rawText) ~= "string" then return nil, "empty" end
    local trimmed = rawText:match("^%s*(.-)%s*$")
    if trimmed == "" then return nil, "empty" end
    local cleaned = trimmed
        :gsub("[Vv][Ee][Cc][Tt][Oo][Rr]3%.[Nn][Ee][Ww]", " ")
        :gsub("[Cc][Ff][Rr][Aa][Mm][Ee]%.[Nn][Ee][Ww]", " ")
    local coords = {}
    for token in cleaned:gmatch("[^%s,|%(%)%[%]%{%}:;=]+") do
        local num = tonumber(token)
        if num and num == num and math.abs(num) ~= math.huge then
            table.insert(coords, num)
        end
    end
    if #coords ~= 3 then return nil, "invalid" end
    return coords, nil
end

function Feature.getPosition()
    local _, hrp = getCharacterParts()
    if not hrp then
        Feature.showNotification("Character not found!", false)
        return nil
    end
    local pos = hrp.Position
    local coordText = string.format("X: %.2f | Y: %.2f | Z: %.2f", pos.X, pos.Y, pos.Z)
    if Config then Config.CoordinateText = coordText end
    Feature.showNotification("Position captured!", true)
    return coordText
end

function Feature.copyCoordinates()
    local coords, err = parseCoordinates(Config and Config.CoordinateText)
    if err then
        Feature.showNotification("Get or type coordinates first!", false)
        return
    end
    local clean = string.format("%s, %s, %s", tostring(coords[1]), tostring(coords[2]), tostring(coords[3]))
    if copyToClipboard(clean) then
        Feature.showNotification("Coordinates copied!", true)
    else
        Feature.showNotification("Clipboard not supported!", false)
    end
end

function Feature.teleportToCoordinates()
    local coords, err = parseCoordinates(Config and Config.CoordinateText)
    if err then
        Feature.showNotification("Invalid coordinates!", false)
        return
    end
    local _, hrp, hum = getCharacterParts()
    if not hrp then
        Feature.showNotification("Character not found!", false)
        return
    end
    if hum and hum.Sit then hum.Sit = false task.wait(0.05) end
    hrp.CFrame = CFrame.new(coords[1], coords[2], coords[3])
    Feature.showNotification("Teleported to coordinates!", true)
end

function Feature.rejoinServer()
    if isRejoining then return end
    isRejoining = true
    Feature.showNotification("Rejoining server...", true)
    task.spawn(function()
        task.wait(0.7)
        local lp = getLocalPlayer()
        if not lp then isRejoining = false return end
        local ok = pcall(function()
            if #Players:GetPlayers() <= 1 or game.JobId == "" then
                TeleportService:Teleport(game.PlaceId, lp)
            else
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
            end
        end)
        if not ok then
            local ok2, err2 = pcall(function() TeleportService:Teleport(game.PlaceId, lp) end)
            if not ok2 then
                isRejoining = false
                Feature.showNotification("Rejoin failed: " .. tostring(err2), false)
            end
        end
    end)
end

-- ============================================
-- INITIALIZE, RESET & CLEANUP
-- ============================================
function Feature.init(config, state)
    Config = config
    State = state
    currentWalkSpeed = (config and tonumber(config.WalkSpeed)) or DEFAULT_WALKSPEED
    currentJumpPower = (config and tonumber(config.JumpPower)) or DEFAULT_JUMPPOWER
    flySpeed = (config and tonumber(config.FlySpeed)) or 60
    isRejoining = false

    rebuildRoleMap()

    local lp = getLocalPlayer()
    if lp then
        -- Default Owner role on self so NameTag appears immediately!
        assignedRoles[lp.UserId] = (config and config.DefaultSelfRole) or "Owner"
        -- Detect country or default to ID
        task.spawn(function()
            local ok, code = pcall(LocalizationService.GetCountryRegionForPlayerAsync, LocalizationService, lp)
            if ok and type(code) == "string" and #code == 2 and (not Config or not Config.CountryCode or Config.CountryCode == "") then
                assignedCountries[lp.UserId] = code
                if Config then Config.CountryCode = code end
                Feature.refreshAllTags()
            end
        end)
    end

    -- Watch players for Overhead NameTags
    Connections.TagPlayerAdded = Players.PlayerAdded:Connect(watchPlayerForTags)
    Connections.TagPlayerRemoving = Players.PlayerRemoving:Connect(function(p)
        removeOverheadTag(p)
        if tagListeners[p] then
            for _, c in ipairs(tagListeners[p]) do pcall(function() c:Disconnect() end) end
            tagListeners[p] = nil
        end
    end)
    for _, p in ipairs(Players:GetPlayers()) do
        watchPlayerForTags(p)
    end

    -- Animated Mic Bubble RenderStepped loop
    Connections.MicAnimLoop = RunService.RenderStepped:Connect(function(dt)
        if not Config or Config.TagsEnabled == false then return end
        local t = os.clock()
        local mode = Config.MicMode or "off"
        local isOn = (mode == "on" or mode == "talk")
        for _, tag in pairs(renderedTags) do
            local mic = tag.Mic
            if mic and mic.Icon and mic.Clip and mic.Fill then
                if mic.On ~= isOn then
                    mic.On = isOn
                    mic.Icon.Image = isOn and MIC_EMPTY or MIC_OFF
                    mic.Clip.Visible = isOn
                    if not isOn then mic.Level = 0 end
                end
                if isOn then
                    local target = 0
                    if mode == "talk" then
                        local syll = math.abs(math.sin(t * 9)) * (0.55 + 0.45 * math.sin(t * 2.3))
                        local pause = math.sin(t * 0.9) > -0.6 and 1 or 0
                        target = math.clamp(syll * pause * 1.1, 0, 1)
                    end
                    local spd = target > mic.Level and 22 or 9
                    mic.Level = mic.Level + (target - mic.Level) * math.min(1, dt * spd)
                    local h = (1 - FILL_BOTTOM) + mic.Level * (FILL_BOTTOM - FILL_TOP)
                    mic.Clip.Size = UDim2.fromScale(1, h)
                    mic.Fill.Size = UDim2.fromScale(1, 1 / h)
                end
            end
        end
    end)
end

function Feature.resetAllFeatures(silent)
    Feature.setFly(false, nil, true)
    Feature.setNoClip(false, true)
    Feature.setGod(false, true)
    Feature.setSpin(false, nil, true)
    Feature.setFollow(nil, true)
    Feature.setView(nil, true)
    Feature.setLaserEyes(false, nil, true)
    Feature.setDisco(false, true)
    Feature.setNightVision(false, true)
    Feature.setBlur(0, true)
    Feature.stopMusic(true)
    Feature.stopEmote(true)
    Feature.setWalkSpeed(DEFAULT_WALKSPEED, true)
    Feature.setJumpPower(DEFAULT_JUMPPOWER, true)
    Feature.setFOV(DEFAULT_FOV, true)
    Feature.endAllEffects(true)
    pcall(function() Feature.applyBodyMod("resetbody", getLocalPlayer()) end)

    for _, o in ipairs(SpawnedObjects) do
        if o and o.Parent then pcall(function() o:Destroy() end) end
    end
    table.clear(SpawnedObjects)

    if not silent then
        Feature.showNotification("All Admin features reset!", true)
    end
end

function Feature.cleanup()
    Feature.resetAllFeatures(true)

    -- Clean up Overhead NameTags and restore default Humanoid display
    for p in pairs(renderedTags) do
        removeOverheadTag(p)
        local char = p and p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer end)
        end
    end
    for p, conns in pairs(tagListeners) do
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    end
    table.clear(tagListeners)
    if tagHolder and tagHolder.Parent then
        pcall(function() tagHolder:Destroy() end)
    end
    tagHolder = nil

    for _, conn in pairs(Connections) do
        if conn and conn.Disconnect then
            pcall(function() conn:Disconnect() end)
        end
    end
    Connections = {}
    isRejoining = false
end

return Feature
