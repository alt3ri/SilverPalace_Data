local s_CSM_SBBSUI_SkinBlindBoxShowUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnConstruct(waitingList)
  self._HandleProxy = nil
  self._OnSkinBlindBoxShowUIFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._ObtainPopupGroup = nil
  self._ObtainItemsClosedBindID = nil
  self._ObtainPopupSwitchBindID = nil
  self._RareItemsEndBindID = nil
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnInitialize(waitingList)
  self._HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SkinBlindBoxShowUI
  })
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnUnInitialize()
  self:_UnRegisterObtainPopup()
  if self._OnSkinBlindBoxShowUIFinishedDelegate then
    self._OnSkinBlindBoxShowUIFinishedDelegate:RemoveAll()
    self._OnSkinBlindBoxShowUIFinishedDelegate = nil
  end
  self._HandleProxy = nil
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionActive(Params)
  _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionActive")
  self._HandleProxy:OnSystemFunctionActiveFinish()
  local ActiveParams = Params.ActiveParams
  if ActiveParams and ActiveParams.SkinBlindBoxShowUI then
    if ActiveParams.SkinBlindBoxShowUI.RewardItem ~= nil and type(ActiveParams.SkinBlindBoxShowUI.RewardItem) == "table" then
      _SP.Logger.LogTable("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionActive: ActiveParams.SkinBlindBoxShowUI.RewardItem=", ActiveParams.SkinBlindBoxShowUI.RewardItem)
      self.RewardItem = _SP.DeepCopyTable(ActiveParams.SkinBlindBoxShowUI.RewardItem, {})
    else
      _SP.Logger.LogWarn("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionActive: ActiveParams.SkinBlindBoxShowUI.RewardItem is valid")
      self:TryExitSystem()
      self._OnSkinBlindBoxShowUIFinishedDelegate:Broadcast()
      return
    end
    if nil ~= ActiveParams.SkinBlindBoxShowUI.SkipAnim and type(ActiveParams.SkinBlindBoxShowUI.SkipAnim) == "boolean" then
      _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionActive: ActiveParams.SkinBlindBoxShowUI.SkipAnim=%s", tostring(ActiveParams.SkinBlindBoxShowUI.SkipAnim))
      self.SkipAnim = ActiveParams.SkinBlindBoxShowUI.SkipAnim
    else
      _SP.Logger.LogWarn("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionActive: ActiveParams.SkinBlindBoxShowUI.SkipAnim is valid, default false")
      self.SkipAnim = false
    end
    if self.SkipAnim then
      if ActiveParams.SkinBlindBoxShowUI.bGrandPrize == true then
        self:OnStartSkinBlindBoxShow()
      else
        self:OnCompleteSkinBlindBoxShow()
      end
    else
      self:OnStartSkinBlindBoxShow()
    end
  else
    self:TryExitSystem()
    self._OnSkinBlindBoxShowUIFinishedDelegate:Broadcast()
    _SP.Logger.LogWarn("s_CSM_GR_GachaResult:OnSystemFunctionActive: ActiveParams is valid")
    return
  end
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionDeActive()
  _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSystemFunctionDeActive")
  self:_UnRegisterObtainPopup()
  local StingerController = self.ViewModel:GetWidgetLuaObject("UMG_SkinMysteryBox_StingerFrame")
  if StingerController and StingerController.bIsShow then
    self.ViewModel:CloseWidget("UMG_SkinMysteryBox_StingerFrame")
  end
  self.RewardItem = nil
  self.SkipAnim = nil
  self._HandleProxy:OnSystemFunctionDeActiveFinish()
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:TryExitSystem()
  if self._HandleProxy then
    self._HandleProxy:TryExitSystem()
  else
    _SP.Logger.LogWarn("s_CSM_SBBSUI_SkinBlindBoxShowUI:TryExitSystem: self._HandleProxy is nil")
  end
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnStartSkinBlindBoxShow()
  _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnStartSkinBlindBoxShow")
  self.ViewModel:OpenWidget("UMG_SkinMysteryBox_StingerFrame")
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnCompleteSkinBlindBoxShow()
  _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:OnCompleteSkinBlindBoxShow")
  self:_UnRegisterObtainPopup()
  self.ViewModel:CloseWidget("UMG_SkinMysteryBox_StingerFrame")
  self:TryExitSystem()
  self._OnSkinBlindBoxShowUIFinishedDelegate:Broadcast()
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:OnSkinBlindBoxVideoFinished()
  if self._ObtainPopupGroup then
    return
  end
  self:_ShowNextObtainPopup()
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_ShowNextObtainPopup()
  self:_UnRegisterObtainPopup()
  local SkinBlindBoxModule = self:GetOtherSubModule("SkinBlindBox")
  local PopupGroup = SkinBlindBoxModule and SkinBlindBoxModule:ShowPendingObtainItems()
  _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:_ShowNextObtainPopup PopupGroup:%s", tostring(PopupGroup))
  if not PopupGroup then
    self:OnCompleteSkinBlindBoxShow()
    return
  end
  if not self:_RegisterObtainPopup(PopupGroup) then
    self:OnCompleteSkinBlindBoxShow()
  end
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_RegisterObtainPopup(PopupGroup)
  if "ObtainRareItemsPopup" == PopupGroup then
    local RareItemsSystem = self:_GetRareItemsSystem()
    if RareItemsSystem then
      self._RareItemsEndBindID = RareItemsSystem:RegisterOnEndShowRareItemsDelegate(self, self._OnRareItemsEnd)
    end
  else
    local ObtainItemsPopupModule = self:GetOtherSubModule("ObtainItemsPopup")
    if not ObtainItemsPopupModule then
      _SP.Logger.LogWarn("s_CSM_SBBSUI_SkinBlindBoxShowUI:_RegisterObtainPopup ObtainItemsPopup is nil")
      return false
    end
    self._ObtainItemsClosedBindID = ObtainItemsPopupModule:RegisterOnObtainItemsUIClosedDelegate(self, self._OnObtainItemsClosed)
  end
  self._ObtainPopupGroup = PopupGroup
  local SwitchBindID = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self._OnObtainPopupSwitchFinished)
  if SwitchBindID and SwitchBindID >= 0 then
    self._ObtainPopupSwitchBindID = SwitchBindID
  elseif "ObtainRareItemsPopup" == PopupGroup then
    _SP.Logger.LogWarn("s_CSM_SBBSUI_SkinBlindBoxShowUI:_RegisterObtainPopup register switch finish failed")
    self:_UnRegisterObtainPopup()
    return false
  end
  return true
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_UnRegisterObtainPopup()
  if self._ObtainItemsClosedBindID then
    local ObtainItemsPopupModule = self:GetOtherSubModule("ObtainItemsPopup")
    if ObtainItemsPopupModule then
      ObtainItemsPopupModule:UnRegisterOnObtainItemsUIClosedDelegate(self._ObtainItemsClosedBindID)
    end
    self._ObtainItemsClosedBindID = nil
  end
  if self._ObtainPopupSwitchBindID then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self._ObtainPopupSwitchBindID)
    self._ObtainPopupSwitchBindID = nil
  end
  if self._RareItemsEndBindID then
    local RareItemsSystem = self:_GetRareItemsSystem()
    if RareItemsSystem then
      RareItemsSystem:UnRegisterOnEndShowRareItemsDelegate(self._RareItemsEndBindID)
    end
    self._RareItemsEndBindID = nil
  end
  self._ObtainPopupGroup = nil
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_GetRareItemsSystem()
  local ObtainRareItemsPopupModule = self:GetOtherSubModule("ObtainRareItemsPopup")
  return ObtainRareItemsPopupModule and ObtainRareItemsPopupModule:GetRareItemsSystem() or nil
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_OnRareItemsEnd(RareItemSource)
  if self._ObtainPopupGroup ~= "ObtainRareItemsPopup" or RareItemSource ~= _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_BLINDBOX_DRAW_REWARD then
    return
  end
  _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:_OnRareItemsEnd show obtain items")
  self:_ShowNextObtainPopup()
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_OnObtainItemsClosed()
  _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:_OnObtainItemsClosed")
  self:OnCompleteSkinBlindBoxShow()
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_OnObtainPopupSwitchFinished(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  local PopupGroup = self._ObtainPopupGroup
  if not PopupGroup then
    return
  end
  local bOpenFailed = SystemFunctionGroup_To == PopupGroup and Result ~= _SP.SystemFunctionController.Config.SwitchResult.Success
  if bOpenFailed then
    _SP.Logger.LogWarn("s_CSM_SBBSUI_SkinBlindBoxShowUI:_OnObtainPopupSwitchFinished switch %s failed", tostring(SystemFunctionGroup_To))
  end
  if "ObtainRareItemsPopup" == PopupGroup then
    local bRareExited = SystemFunctionGroup_From == PopupGroup and SystemFunctionGroup_To ~= PopupGroup
    if bRareExited or bOpenFailed then
      _SP.Logger.LogFormat("s_CSM_SBBSUI_SkinBlindBoxShowUI:_OnObtainPopupSwitchFinished rare popup end, show obtain items")
      self:_ShowNextObtainPopup()
    end
    return
  end
  if bOpenFailed then
    self:OnCompleteSkinBlindBoxShow()
  end
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:RegisterSkinBlindBoxShowUIFinished(luaobject, callback, ...)
  if not self._OnSkinBlindBoxShowUIFinishedDelegate then
    _SP.Logger.LogWarn("s_CSM_SBBSUI_SkinBlindBoxShowUI:RegisterSkinBlindBoxShowUIFinished: delegate is nil")
    return nil
  end
  return self._OnSkinBlindBoxShowUIFinishedDelegate:Register(luaobject, callback, ...)
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:_BroadcastShowUIFinished()
  if self._OnSkinBlindBoxShowUIFinishedDelegate then
    self._OnSkinBlindBoxShowUIFinishedDelegate:Broadcast()
  end
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:UnRegisterSkinBlindBoxShowUIFinished(BindID)
  if self._OnSkinBlindBoxShowUIFinishedDelegate then
    self._OnSkinBlindBoxShowUIFinishedDelegate:UnRegister(BindID)
  end
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:GetRewardItem()
  return _SP.DeepCopyTable(self.RewardItem, {})
end

function s_CSM_SBBSUI_SkinBlindBoxShowUI:GetSkipAnim()
  return self.SkipAnim
end

return s_CSM_SBBSUI_SkinBlindBoxShowUI
