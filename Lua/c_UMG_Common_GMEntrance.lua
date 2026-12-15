local c_UMG_Common_GMEntrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_GMEntrance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  if self.ParentSubModule and type(self.ParentSubModule.SyncGMButtonVisible) == "function" then
    self.ParentSubModule:SyncGMButtonVisible()
  end
end

function c_UMG_Common_GMEntrance:OnShow()
  if self.ParentSubModule and type(self.ParentSubModule.SyncGMButtonVisible) == "function" then
    self.ParentSubModule:SyncGMButtonVisible()
  end
  if self.ParentSubModule and "function" == type(self.ParentSubModule.GetOtherSubModule) then
    local qagm = self.ParentSubModule:GetOtherSubModule("QAGMSubModule")
    if qagm and "function" == type(qagm.SyncEntranceButtonVisible) then
      qagm:SyncEntranceButtonVisible()
    end
  end
end

function c_UMG_Common_GMEntrance:OnHidden()
end

function c_UMG_Common_GMEntrance:Button_GM_OnButtonClicked()
  if self.bIsShow == false or self.IsTearingDown == true then
    return false
  end
  return self.ParentSubModule:OpenGMPanel("UMG_Common_GMUI")
end

function c_UMG_Common_GMEntrance:BindEvent_Button_Debug_OnClicked()
  if self.bIsShow == false or self.IsTearingDown == true then
    return false
  end
  return self.ParentSubModule:OpenGMPanel("UMG_Common_DebugPanel")
end

return c_UMG_Common_GMEntrance
