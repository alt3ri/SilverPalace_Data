local SM_Common_GuideTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_GuideTips.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GuideTips/SMC_Common_GuideTips"):New()
SM_Common_GuideTips.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GuideTips/SL_Common_GuideTips"):New()

function SM_Common_GuideTips:OnInitialize(MainModuleConfig)
  self.OnGuideTipsStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGuideTipsSystemActiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GuideTipsDisabledForAutomationTest = false
end

function SM_Common_GuideTips:OnUnInitialize()
  self.OnGuideTipsSystemActiveDelegate:RemoveAll()
end

function SM_Common_GuideTips:OnGuideStart_ForAutomationTest(func)
  self.OnGuideTipsStartDelegate:Broadcast(func)
end

function SM_Common_GuideTips:RegistOnGuideStart_ForAutomationTest(luaobject, callback, ...)
  return self.OnGuideTipsStartDelegate:Register(luaobject, callback, ...)
end

function SM_Common_GuideTips:GuideTipsDisabled_ForAutomationTest()
  self.GuideTipsDisabledForAutomationTest = true
  local GuideDataSys = self:GetSubModuleSystem("GuideData")
  if nil ~= GuideDataSys then
    GuideDataSys:OnSystemExit_ForAutomationTest()
  end
  local GSDGuideDataSys = self:GetSubModuleSystem("GSD_GuideData")
  if nil ~= GSDGuideDataSys then
    GSDGuideDataSys:OnSystemExit_ForAutomationTest()
  end
end

function SM_Common_GuideTips:GuideTipsEnabled_ForAutomationTest()
  self.GuideTipsDisabledForAutomationTest = false
end

function SM_Common_GuideTips:GetGuideTipsDisabled()
  return self.GuideTipsDisabledForAutomationTest
end

function SM_Common_GuideTips:RegisterGuideTipsSystemActiveDelegate(luaobject, callback, ...)
  return self.OnGuideTipsSystemActiveDelegate:Register(luaobject, callback, ...)
end

function SM_Common_GuideTips:UnRegisterGuideTipsSystemActiveDelegate(bind_id)
  self.OnGuideTipsSystemActiveDelegate:UnRegister(bind_id)
end

function SM_Common_GuideTips:BroadcastGuideTipsSystemActive(guide_step_id)
  self.OnGuideTipsSystemActiveDelegate:Broadcast(guide_step_id)
end

function SM_Common_GuideTips:OpenGuideWidget(GuideBookID, PopupGuideID)
  local GuideSystem = self:GetSubModuleSystem("GuideData")
  if nil ~= GuideSystem then
    GuideSystem:OpenGuideWidget(GuideBookID, PopupGuideID)
  end
end

return SM_Common_GuideTips
