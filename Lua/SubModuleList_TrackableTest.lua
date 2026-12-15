local SubModuleList_TrackableTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleSubModuleList)
local SubModuleList_BigWorld = require("Module/MainModule_BigWorld/SubModuleList_BigWorld")
local BaseSubModules = {
  table.unpack(SubModuleList_BigWorld.value)
}
local InsertIndex = #BaseSubModules + 1
for Index, Config in ipairs(BaseSubModules) do
  if Config.SubModuleName == "GMSubModule" then
    InsertIndex = Index
    break
  end
end
table.insert(BaseSubModules, InsertIndex, {
  SubModuleName = "CoverAbility",
  SubModulePath = "/Module/CommonSubModule/SubModule_CoverAbility/SM_Common_CoverAbility"
})
InsertIndex = InsertIndex + 1
table.insert(BaseSubModules, InsertIndex, {
  SubModuleName = "TrackableGameplay",
  SubModuleGroup = "StoryTrack",
  SubModulePath = "/Module/MainModule_Story/SM_S_TrackableGameplay/SM_S_TrackableGameplay"
})
InsertIndex = InsertIndex + 1
table.insert(BaseSubModules, InsertIndex, {
  SubModuleName = "UITrackableGameplay",
  SubModuleGroup = "MainHUD_StoryTrackUI",
  SubModulePath = "/Module/CommonSubModule/SubModule_UITrackableGameplay/SM_Common_UITrackableGameplay"
})
InsertIndex = InsertIndex + 1
table.insert(BaseSubModules, InsertIndex, {
  SubModuleName = "TrackableTest",
  SubModulePath = "/Module/MainModule_TrackableTest/SM_TT_TrackableTest/SM_TT_TrackableTest"
})
SubModuleList_TrackableTest.value = BaseSubModules
return SubModuleList_TrackableTest
