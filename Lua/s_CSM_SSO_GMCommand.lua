local s_CSM_SSO_GMCommand = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SSO_GMCommand:OnInitialize()
  self.GM_Category = "SystemStateObserver"
  self:GMAddDebugPanel()
  self.Observer = self:GetSubModuleOtherSystem("Observer")
  self.ObserverCoreTick = self.Observer.OnCoreTick
end

function s_CSM_SSO_GMCommand:GMAddDebugPanel()
end

function s_CSM_SSO_GMCommand:OnComboBoxSelectedChanged(PostProcessing, index)
  _SP.Logger.Log("s_CSM_SSO_GMCommand:OnComboBoxSelectedChanged " .. tostring(PostProcessing) .. " index " .. tostring(index))
end

function s_CSM_SSO_GMCommand:DisableCoreTick()
  function self.Observer.OnCoreTick()
  end
end

function s_CSM_SSO_GMCommand:EnableCoreTick()
  self.Observer.OnCoreTick = self.ObserverCoreTick
end

return s_CSM_SSO_GMCommand
