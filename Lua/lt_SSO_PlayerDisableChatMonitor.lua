local lt_SSO_PlayerDisableChatMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_PlayerDisableChatMonitor:OnConstruct_Derived()
  local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
  if not Socialization then
    _SP.Logger.Log("[SystemStateObserver] lt_SSO_PlayerDisableChatMonitor: Socialization not found")
    return
  end
  self.FriendSettingsChangedHandle = Socialization:RegisterOnFriendSettingsChangedDelegate(self, self._OnFriendSettingsChanged)
end

function lt_SSO_PlayerDisableChatMonitor:_OnFriendSettingsChanged(SettingType, Value)
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  if nil == EnumTable then
    return
  end
  if SettingType == EnumTable.FRIEND_SETTING_ALLOW_CHAT then
    self:OnStateChanged(0 == Value)
  end
end

function lt_SSO_PlayerDisableChatMonitor:OnUnInitialize_Derived()
  if self.FriendSettingsChangedHandle then
    local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
    if Socialization then
      Socialization:UnRegisterOnFriendSettingsChangedDelegate(self.FriendSettingsChangedHandle)
    end
    self.FriendSettingsChangedHandle = nil
  end
end

function lt_SSO_PlayerDisableChatMonitor:GetName()
  return "PlayerDisableChat"
end

return _SP.LuaClass(lt_SSO_PlayerDisableChatMonitor)
