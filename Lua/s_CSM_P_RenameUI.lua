local s_CSM_P_RenameUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RENAME_TIME_TICK_INTERVAL = 1
local RENAME_DEFAULT_INTERVAL_HOURS = 72
local RenameTargetType = {self = 1, Parent = 2}

function s_CSM_P_RenameUI:OnConstruct()
end

function s_CSM_P_RenameUI:OnInitialize()
  self._handle_proxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.RenameUI,
    WidgetName = "UMG_Profile_ChangeName"
  })
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self._rename_time_to_ui_bind = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._unlock_rename_ui_bind = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_name_changed_bind_id = self:GetSocialization():RegisterPlayerNameChangedDelegate(self, self.OnPlayerNameChanged)
  self._player_family_role_name_changed_bind_id = self:GetSocialization():RegisterPlayerFamilyRoleNameChangedDelegate(self, self.OnPlayerFamilyRoleNameChanged)
  self._time_tick_accumulator = 0
  self._bRenameRequestInFlight = false
  self.RenameTarget = RenameTargetType.self
end

function s_CSM_P_RenameUI:OnUnInitialize()
  if self._player_name_changed_bind_id ~= nil then
    self:GetSocialization():UnRegisterPlayerNameChangedDelegate(self._player_name_changed_bind_id)
    self._player_name_changed_bind_id = nil
  end
  if nil ~= self._player_family_role_name_changed_bind_id then
    self:GetSocialization():UnRegisterPlayerFamilyRoleNameChangedDelegate(self._player_family_role_name_changed_bind_id)
    self._player_family_role_name_changed_bind_id = nil
  end
  if self._rename_time_to_ui_bind then
    self._rename_time_to_ui_bind:RemoveAll()
    self._rename_time_to_ui_bind = nil
  end
  if self._unlock_rename_ui_bind then
    self._unlock_rename_ui_bind:RemoveAll()
    self._unlock_rename_ui_bind = nil
  end
  self._bRenameRequestInFlight = false
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_P_RenameUI:OnCoreTick(DeltaTime)
  self._time_tick_accumulator = self._time_tick_accumulator + (DeltaTime or 0)
  if self._time_tick_accumulator < RENAME_TIME_TICK_INTERVAL then
    return
  end
  self._time_tick_accumulator = self._time_tick_accumulator - RENAME_TIME_TICK_INTERVAL
  local tipsText, timeText = self:GetRenameTimeDisplayInfo()
  self._rename_time_to_ui_bind:Broadcast(tipsText, timeText)
end

function s_CSM_P_RenameUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local RenameParam = Params and Params.ActiveParams and Params.ActiveParams.RenameUI
  self.RenameTarget = RenameTargetType.self
  if RenameParam and RenameParam.RenameTargetParam == "Parent" then
    self.RenameTarget = RenameTargetType.Parent
  end
  s_CSM_P_RenameUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_CSM_P_RenameUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._bRenameRequestInFlight = false
  self.RenameTarget = RenameTargetType.self
  s_CSM_P_RenameUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_CSM_P_RenameUI:OnChangeNameWidgetHide()
  if self._bRenameRequestInFlight then
    return
  end
  if _SP.SystemFunctionController:IsGroupDeActivating("RenameUI") then
    return
  end
  self:TryExitSystem()
end

function s_CSM_P_RenameUI:TryExitSystem()
  local ActiveSwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RenameUI)
  if nil == ActiveSwitcherHandle then
    return false
  end
  return self._handle_proxy:TryExitSystem(self._handle_proxy.SwitchHandle.Context.DeActiveReason, self._handle_proxy.SwitchHandle.Context.DeActiveParams)
end

function s_CSM_P_RenameUI:OnPlayerNameChanged(result, new_name, old_name)
  if not self._bRenameRequestInFlight then
    return
  end
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return
  end
  self._bRenameRequestInFlight = false
  if 0 ~= result then
    self._unlock_rename_ui_bind:Broadcast()
    return
  end
  self:ShowRenameSuccessFeedback()
  self:TryExitSystem()
end

function s_CSM_P_RenameUI:OnPlayerFamilyRoleNameChanged(result, new_name, old_name)
  if not self._bRenameRequestInFlight then
    return
  end
  if self:GetRenameTarget() ~= RenameTargetType.Parent then
    return
  end
  self._bRenameRequestInFlight = false
  if 0 ~= result then
    self._unlock_rename_ui_bind:Broadcast()
    return
  end
  self:ShowRenameSuccessFeedback()
  self:TryExitSystem()
end

function s_CSM_P_RenameUI:ShowToastByID(toastID)
  if type(toastID) ~= "number" or toastID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if nil ~= PopupSystem then
    PopupSystem:ShowToastWidgetByID(toastID)
  end
end

function s_CSM_P_RenameUI:ShowRenameSuccessFeedback()
  self:ShowToastByID(self:localizationTextIDByKey("RenameSuccessToast"))
end

function s_CSM_P_RenameUI:ShowSameNameToastAndExit()
  self:ShowToastByID(self:localizationTextIDByKey("SameName"))
  self:TryExitSystem()
end

function s_CSM_P_RenameUI:LocalCheckName(name)
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return false, nil
  end
  local OtherRoleName = self:GetOppositeRoleName()
  if nil ~= OtherRoleName and name == OtherRoleName then
    local TipKey = self:GetRenameTarget() == RenameTargetType.Parent and "SameSelfName" or "SameParentName"
    return false, self:localizationTextIDByKey(TipKey)
  end
  local is_valid = self.ParentSubModule.SensitiveWord:CheckValidWord(name)
  if not is_valid then
    return false, self:localizationTextIDByKey("InvalidWord")
  end
  local text_length = self.ParentSubModule.SensitiveWord:GetTextLength(name)
  local name_length_limit = self:GetNameLengthLimit()
  if type(name_length_limit) == "number" and text_length > name_length_limit then
    return false, self:localizationTextIDByKey("NameTooLong")
  end
  local name_number_length = self.ParentSubModule.SensitiveWord:GetNumberCharacterCount(name)
  local name_number_length_limit = self:GetNameNumberLengthLimit()
  if type(name_number_length_limit) == "number" and name_number_length > name_number_length_limit then
    return false, self:localizationTextIDByKey("NameNumberTooLong")
  end
  return true
end

function s_CSM_P_RenameUI:IsSameAsCurrentName(name)
  local CurrentName = self:GetCurrentTargetName()
  return nil ~= CurrentName and name == CurrentName
end

function s_CSM_P_RenameUI:CheckSensitiveBlock(name)
  name = name or ""
  if self:GetNameLength(name) <= 0 then
    return false, nil
  end
  local name_length_limit = self:GetNameLengthLimit()
  if type(name_length_limit) == "number" and name_length_limit < self:GetNameLength(name) then
    return false, self:localizationTextByKey("NameTooLong")
  end
  if self:IsInRenameCooldown() then
    return false, nil
  end
  return true, nil
end

function s_CSM_P_RenameUI:GetNameLength(name)
  if type(name) ~= "string" then
    return 0
  end
  return self.ParentSubModule.SensitiveWord:GetTextLength(name)
end

function s_CSM_P_RenameUI:GetNameLengthLimit()
  local Socialization = self:GetSocialization()
  return nil ~= Socialization and Socialization:GetNameLengthLimit() or 14
end

function s_CSM_P_RenameUI:GetNameNumberLengthLimit()
  return tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "NameNumberLengthLimit")) or 6
end

function s_CSM_P_RenameUI:OnConfirmName(name)
  local bSent = false
  if self:GetRenameTarget() == RenameTargetType.Parent then
    bSent = self:GetSocialization():Request_RenameFamilyRole(name)
  else
    bSent = self:GetSocialization():Request_Rename(name)
  end
  if bSent then
    self._bRenameRequestInFlight = true
  end
  return bSent
end

function s_CSM_P_RenameUI:IsInRenameCooldown()
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return false
  end
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return (Socialization:GetPlayerFamilyRenameRemainingSeconds() or 0) > 0
  end
  return (Socialization:GetPlayerRenameRemainingSeconds() or 0) > 0
end

function s_CSM_P_RenameUI:GetTitleText()
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return self:localizationTextByKey("ParentTitle")
  end
  return self:localizationTextByKey("Title")
end

function s_CSM_P_RenameUI:GetConfirmButtonTextID()
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return self:localizationTextIDByKey("ParentConfirmButton")
  end
  return self:localizationTextIDByKey("ConfirmBtn")
end

function s_CSM_P_RenameUI:GetTwiceConfirmPopupContent()
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return self:localizationTextByKey("ParentDialogContent")
  end
  return self:localizationTextByKey("DialogContent")
end

function s_CSM_P_RenameUI:GetChangeNameIntervalSeconds()
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return nil
  end
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return Socialization:GetChangeFamilyNameIntervalSeconds()
  end
  return Socialization:GetChangeNameIntervalSeconds()
end

function s_CSM_P_RenameUI:GetRenameRemainingTimeString()
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return nil
  end
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return Socialization:GetPlayerFamilyRenameRemainingTimeString()
  end
  return Socialization:GetPlayerRenameRemainingTimeString()
end

function s_CSM_P_RenameUI:GetCurrentTargetName()
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return nil
  end
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return Socialization:GetPlayerFamilyRoleName()
  end
  return Socialization:GetPlayerName()
end

function s_CSM_P_RenameUI:GetOppositeRoleName()
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return nil
  end
  if self:GetRenameTarget() == RenameTargetType.Parent then
    return Socialization:GetPlayerName()
  end
  return Socialization:GetPlayerFamilyRoleName()
end

function s_CSM_P_RenameUI:GetRenameIntervalHours()
  local Socialization = self:GetSocialization()
  local interval_seconds = 0
  if nil ~= Socialization then
    interval_seconds = self:GetChangeNameIntervalSeconds()
  end
  if type(interval_seconds) ~= "number" or interval_seconds <= 0 then
    return RENAME_DEFAULT_INTERVAL_HOURS
  end
  local hours = math.floor(interval_seconds / 3600)
  if hours <= 0 then
    return RENAME_DEFAULT_INTERVAL_HOURS
  end
  return hours
end

function s_CSM_P_RenameUI:GetRenameTimeDisplayInfo()
  local Socialization = self:GetSocialization()
  if nil == Socialization then
    return nil, nil
  end
  if self:IsInRenameCooldown() then
    local remaining_str = self:GetRenameRemainingTimeString()
    if nil == remaining_str then
      return nil, nil
    end
    local UntilCanChangeText = self:localizationTextByKey("UntilCanChange") or ""
    return UntilCanChangeText, remaining_str
  end
  local tips_text = self:localizationTextByKey("RenameCooldownTips") or ""
  if "" == tips_text then
    return nil, nil
  end
  return string.gsub(tips_text, "{0}", tostring(self:GetRenameIntervalHours())), nil
end

function s_CSM_P_RenameUI:RegisterRenameTimeToUIDelegate(luaobject, callback, ...)
  return self._rename_time_to_ui_bind:Register(luaobject, callback, ...)
end

function s_CSM_P_RenameUI:UnRegisterRenameTimeToUIDelegate(bindId)
  self._rename_time_to_ui_bind:UnRegister(bindId)
end

function s_CSM_P_RenameUI:RegisterUnlockRenameUIDelegate(luaobject, callback, ...)
  return self._unlock_rename_ui_bind:Register(luaobject, callback, ...)
end

function s_CSM_P_RenameUI:UnRegisterUnlockRenameUIDelegate(bindId)
  self._unlock_rename_ui_bind:UnRegister(bindId)
end

function s_CSM_P_RenameUI:GetRenameTarget()
  return self.RenameTarget
end

function s_CSM_P_RenameUI:GetSocialization()
  return self.ParentSubModule.Socialization
end

function s_CSM_P_RenameUI:localizationTextIDByKey(key)
  local ChangeNameTips = self.ParentSubModule.SubModuleConfig.ChangeNameTips
  return ChangeNameTips and ChangeNameTips[key] or nil
end

function s_CSM_P_RenameUI:localizationTextByKey(key)
  local trans_index = self:localizationTextIDByKey(key)
  return nil ~= trans_index and _SP.MultiLanguageManager:GetLanguageTransData(trans_index) or nil
end

return s_CSM_P_RenameUI
