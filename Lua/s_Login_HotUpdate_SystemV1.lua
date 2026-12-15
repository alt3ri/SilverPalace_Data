local s_Login_HotUpdate_SystemV1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Login_HotUpdate_SystemV1:OnConstruct()
  self.LoadingPercent = 0
  self.maxLoadingPercent = 100
  self.bStartHotUpdate = false
  self.OnPercentChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_Login_HotUpdate_SystemV1:OnUnInitialize()
end

function s_Login_HotUpdate_SystemV1:StartHotUpdate()
  self.bStartHotUpdate = true
end

function s_Login_HotUpdate_SystemV1:EndHotUpdate()
  self.bStartHotUpdate = false
end

function s_Login_HotUpdate_SystemV1:OnCoreTick()
  if self.bStartHotUpdate == true then
    self.LoadingPercent = math.min(self.LoadingPercent + 5, self.maxLoadingPercent)
    self.OnPercentChanged:Broadcast()
  end
end

function s_Login_HotUpdate_SystemV1:OnGlobalSystemLoadOver()
end

function s_Login_HotUpdate_SystemV1:GetLoadingPercent()
  return self.LoadingPercent / 100
end

function s_Login_HotUpdate_SystemV1:NeedHotUpdate()
  return self.LoadingPercent < 1
end

return s_Login_HotUpdate_SystemV1
