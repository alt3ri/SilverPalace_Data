local lt_SSO_PlayerDisableRecvRecommendMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")

function lt_SSO_PlayerDisableRecvRecommendMonitor:OnConstruct_Derived()
  local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
  if not Socialization then
    _SP.Logger.Log("[SystemStateObserver] lt_SSO_PlayerDisableRecvRecommendMonitor: Socialization not found")
    return
  end
  self.FriendSettingsChangedHandle = Socialization:RegisterOnFriendSettingsChangedDelegate(self, self._OnFriendSettingsChanged)
end

function lt_SSO_PlayerDisableRecvRecommendMonitor:_OnFriendSettingsChanged(SettingType, Value)
  local EnumTable = _SP.MsgEnum and _SP.MsgEnum.EnmFriendSettingType
  if nil == EnumTable then
    return
  end
  if SettingType == EnumTable.FRIEND_SETTING_RECV_SYS_RECOMMEND then
    self:OnStateChanged(0 == Value)
  end
end

function lt_SSO_PlayerDisableRecvRecommendMonitor:OnUnInitialize_Derived()
  if self.FriendSettingsChangedHandle then
    local Socialization = self.ParentSubModule:GetOtherSubModule("Socialization")
    if Socialization then
      Socialization:UnRegisterOnFriendSettingsChangedDelegate(self.FriendSettingsChangedHandle)
    end
    self.FriendSettingsChangedHandle = nil
  end
end

function lt_SSO_PlayerDisableRecvRecommendMonitor:GetName()
  return "PlayerDisableRecvRecommend"
end

return _SP.LuaClass(lt_SSO_PlayerDisableRecvRecommendMonitor)
