local s_VU_VU_StartUpDev = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_VU_VU_StartUpDev:OnConstruct()
  self.ImageAlphaPercent = 0
  self.ToHide = false
  self.LoadOver = true
  self.bDoTick = true
  self.canClickRepair = true
  self.canClickLogin = true
  self.isAnnouncementVisible = false
  self.isLoginPromptVisible = false
  self.clickLoginTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.clickLoginTimer:Bind(self, self.OnSetCanClickLogin)
  self.clickRepairTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.clickRepairTimer:Bind(self, self.OnSetCanClickRepair)
  self.OnSplashAnimTick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.loginPromptOutAnimTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.loginPromptOutAnimTimer:Bind(self, self.SetLoginPromptHidden)
  self.OnLoginPromptOutAnimEnd = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnnouncementTick = _SP.DeclarationUtil.LuaDelegate()
end

function s_VU_VU_StartUpDev:OnUnInitialize()
  if self.clickLoginTimer ~= nil then
    self.clickLoginTimer:UnBind()
    self.clickLoginTimer:Reset()
    self.clickLoginTimer = nil
  end
  if nil ~= self.clickRepairTimer then
    self.clickRepairTimer:UnBind()
    self.clickRepairTimer:Reset()
    self.clickRepairTimer = nil
  end
  if nil ~= self.loginPromptOutAnimTimer then
    self.loginPromptOutAnimTimer:UnBind()
    self.loginPromptOutAnimTimer:Reset()
    self.loginPromptOutAnimTimer = nil
  end
end

function s_VU_VU_StartUpDev:OnSetCanClickRepair()
  self.canClickRepair = true
end

function s_VU_VU_StartUpDev:OnSetCanClickLogin()
  self.canClickLogin = true
end

function s_VU_VU_StartUpDev:OnAnnouncementHidden()
  self.isAnnouncementVisible = false
end

function s_VU_VU_StartUpDev:OnAnnouncementVisible()
  self.isAnnouncementVisible = true
end

function s_VU_VU_StartUpDev:SetLoginPromptHidden()
  self.isLoginPromptVisible = false
  self.OnLoginPromptOutAnimEnd:ExecuteIfBind()
end

function s_VU_VU_StartUpDev:OnLoginPromptVisible()
  self.isLoginPromptVisible = true
  self.loginPromptOutAnimTimer:Start(false, 2.5)
end

function s_VU_VU_StartUpDev:OnCoreTick(DeltaTime)
  if self.clickLoginTimer and not self.canClickLogin then
    self.clickLoginTimer:TickEvent(DeltaTime)
    self.clickLoginTimer:Start(false, 1)
  end
  if self.clickRepairTimer and not self.canClickRepair then
    self.clickRepairTimer:TickEvent(DeltaTime)
    self.clickRepairTimer:Start(false, 1)
  end
  if self.loginPromptOutAnimTimer and self.isLoginPromptVisible then
    self.loginPromptOutAnimTimer:TickEvent(DeltaTime)
  end
  if self.isAnnouncementVisible then
    self.OnAnnouncementTick:ExecuteIfBind()
  end
  self.OnSplashAnimTick:Broadcast(DeltaTime)
end

function s_VU_VU_StartUpDev:GetImageAlphaPercent()
  return self.ImageAlphaPercent / 100
end

function s_VU_VU_StartUpDev:OnLoadStartBGOver()
  self.LoadOver = true
end

return s_VU_VU_StartUpDev
