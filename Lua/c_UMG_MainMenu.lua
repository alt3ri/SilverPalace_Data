local c_UMG_MainMenu = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainMenu:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PlayerName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Level = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NowExp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaxExp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WorldLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Exp = _SP.CommonDefine.WidgetLuaBindingType.float,
    Visibility_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Top_2 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_3 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_4 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_5 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Top_6 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    BigWorldTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WorldLevelTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Visibility_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Lock_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Name_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SText_GetAwayFromStack = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_GetAwayFromStack_Hover = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LevelMaxVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_Top_1 = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Visibility_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Name_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Visibility_Lock_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Banned_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Opac_Left_1 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_2 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_3 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_4 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_5 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_6 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_7 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_8 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Left_9 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_1 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_2 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_3 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_4 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_5 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_6 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_7 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_8 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_9 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Opac_Right_10 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Visibility_Top_Focus_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Focus_5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Visibility_Top_Img_Focus = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Protagonist_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  local popupModule = self:GetOtherSubModule("Popup")
  if popupModule then
    self.PopupSystem = popupModule:GetSubModuleSystem("PopupSystem")
  end
  self.QuickWheelModule = self:GetOtherSubModule("QuickWheelModule")
  self.GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if self.GameBigWorldTimeModule then
    self.TimeChangeListener = self.GameBigWorldTimeModule:RegisterGameTimeChange(self, self.UpdateTime)
  end
  self.SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  if not self.SystemFunctionControllerModule then
    _SP.Logger.LogError("c_UMG_MainMenu:OnInitialize SystemFunctionControllerModule is nil")
    return
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.OnButtonClicked_Map = {
    exit = self.Button_Exit_OnButtonClicked
  }
  self.LeftButtonIndex2Name = {}
  self.RightButtonIndex2Name = {}
  self.TopButtonIndex2Name = {}
  self.TopButtonStyleValue = {}
  self.bOpened = false
  self.LastMenuButtonNavigationItemId = nil
  self.LastLeaveNavigationItemId = nil
  self.LastRightCornerNavigationItemId = nil
  self.bNavigatingRightCorner = false
  self.bIgnoreLastLeaveNavigationItemId = false
  self.InputDeviceChangedHandle = nil
  self.RedDotWidgetRegisterIDList = {}
  local PathInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuPathTable)
  self.IconPath = PathInfos[1].IconPath
  if not self.IconPath then
    _SP.Logger.LogCfgError("C_MainMenuPathTable", nil, nil, "c_UMG_MainMenu:InitButtonInfos MainMenuPathTable[1].IconPath is nil")
    return
  end
  self:InitButtonsEvent()
  self.BindBtnAway_Hovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_GetAwayFromStack.OnHovered, self, self.OnBtnAwayHovered)
  self.BindBtnAway_UnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_GetAwayFromStack.OnUnHovered, self, self.OnBtnAwayUnHovered)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:InitMainCharacterImage()
end

function c_UMG_MainMenu:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  return false
end

function c_UMG_MainMenu:ReturnToLastMenuItemNavigation()
  if self.LastMenuButtonNavigationItemId ~= nil and self.bNavigatingRightCorner then
    _SP.UIManager:NavigationToItem(self.LastMenuButtonNavigationItemId)
    self:SetWidgetLuaBindingValue("Visibility_Top_Img_Focus", UE.ESlateVisibility.Collapsed)
    self.LastMenuButtonNavigationItemId = nil
    self.LastRightCornerNavigationItemId = nil
    self.bNavigatingRightCorner = false
    self:UpdateOperation()
  end
end

function c_UMG_MainMenu:ResetNavigationToDefault()
  self:ReturnToLastMenuItemNavigation()
  self.LastLeaveNavigationItemId = nil
  self.LastRightCornerNavigationItemId = nil
  self.bNavigatingRightCorner = false
  self.bIgnoreLastLeaveNavigationItemId = true
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.Button_Left_1)
end

function c_UMG_MainMenu:CheckLastLeaveNavigationItem()
  if self.bIgnoreLastLeaveNavigationItemId == false then
    if self.LastLeaveNavigationItemId then
      _SP.UIManager:NavigationToItem(self.LastLeaveNavigationItemId)
      self.LastLeaveNavigationItemId = nil
    end
  else
    self.bIgnoreLastLeaveNavigationItemId = false
  end
end

function c_UMG_MainMenu:ReportButtonClick(Name)
  if self.QuickWheelModule then
    local helper = self.QuickWheelModule:GetMenu_TrackHelper()
    local redDotID = self.ParentSubModule:GetRedDotIDByJumpID(Name)
    helper:ReportButtonClick(Name, redDotID)
  end
end

function c_UMG_MainMenu:ReportGetAwayFromStuckClick()
  if self.QuickWheelModule then
    local helper = self.QuickWheelModule:GetMenu_TrackHelper()
    helper:ReportGetAwayFromStuckClick()
  end
end

function c_UMG_MainMenu:InitButtonsEvent()
  local leftCount, rightCount, topCount = 9, 10, 6
  for i = 1, leftCount do
    self[table.concat({
      "Button_Left_",
      i,
      "_OnButtonClicked"
    })] = function()
      local Name = self.LeftButtonIndex2Name[i]
      self:ReportButtonClick(Name)
      if type(Name) == "number" then
        _SP.SystemFunctionController:ExecuteSystemJump(Name, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
        return
      elseif type(Name) == "string" then
        local btnHander = self.OnButtonClicked_Map[Name]
        if btnHander then
          btnHander(self)
          return
        end
      end
      self:ShowToast()
    end
  end
  for i = 1, rightCount do
    self[table.concat({
      "Button_Right_",
      i,
      "_OnButtonClicked"
    })] = function()
      local Name = self.RightButtonIndex2Name[i]
      self:ReportButtonClick(Name)
      if type(Name) == "number" then
        _SP.SystemFunctionController:ExecuteSystemJump(Name, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
        return
      elseif type(Name) == "string" then
        local btnHander = self.OnButtonClicked_Map[Name]
        if btnHander then
          btnHander(self)
          return
        end
      end
      self:ShowToast()
    end
  end
  for i = 1, topCount do
    self[table.concat({
      "Button_Top_",
      i,
      "_OnButtonClicked"
    })] = function()
      local Name = self.TopButtonIndex2Name[i]
      self:ReportButtonClick(Name)
      if type(Name) == "number" then
        _SP.SystemFunctionController:ExecuteSystemJump(Name, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
        return
      elseif type(Name) == "string" then
        local btnHander = self.OnButtonClicked_Map[Name]
        if btnHander then
          btnHander(self)
          return
        end
      end
      self:ShowToast()
    end
    self[table.concat({
      "Button_Top_",
      i,
      "_OnButtonHovered"
    })] = function()
      self:SetTopButtonHoverStyle(i, 1)
    end
    self[table.concat({
      "Button_Top_",
      i,
      "_OnButtonUnhovered"
    })] = function()
      self:SetTopButtonHoverStyle(i, -1)
    end
    self[table.concat({
      "Button_Top_",
      i,
      "_OnButtonPressed"
    })] = function()
      self:SetTopButtonHoverStyle(i, 10)
    end
    self[table.concat({
      "Button_Top_",
      i,
      "_OnButtonReleased"
    })] = function()
      self:SetTopButtonHoverStyle(i, -10)
    end
  end
end

function c_UMG_MainMenu:OnCloseMenuKey()
  if self.bOpened then
    self.ParentSubModule:CloseMainMenu()
  end
end

function c_UMG_MainMenu:OnUnInitialize()
  if self.GameBigWorldTimeModule and self.TimeChangeListener then
    self.GameBigWorldTimeModule:UnregisterGameTimeChange(self.TimeChangeListener)
    self.TimeChangeListener = nil
  end
  if self.BindBtnAway_Hovered then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBtnAway_Hovered)
    self.BindBtnAway_Hovered = nil
  end
  if self.BindBtnAway_UnHovered then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBtnAway_UnHovered)
    self.BindBtnAway_UnHovered = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.LeftButtonIndex2Name = {}
  self.RightButtonIndex2Name = {}
  self.TopButtonIndex2Name = {}
  self.TopButtonStyleValue = {}
  self:UnRegisterAllRedDotWidget()
end

function c_UMG_MainMenu:OnShow()
  self.bOpened = true
  self:InitButtonInfos()
  self:InitTime()
  self:InitStaticTrans()
  self:SetWidgetLuaBindingValue("Vis_GetAwayFromStack_Hover", UE.ESlateVisibility.Collapsed)
  _SP.MusicManager:RepostMap(nil, "MainMenuShow")
  self:UpdatePlayName()
  self:UpdatePlayerIcon()
  self:UpdateLevel()
  self:UpdateWorldLevel()
  self:SetWidgetLuaBindingValue("Visibility_Top_Img_Focus", UE.ESlateVisibility.Collapsed)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:CheckLastLeaveNavigationItem()
  self.CommonAnimationHandleID = self:RegisterCommonOutAnimationEndDelegate(self, self.OnPlayCommonOutAnimEnd)
  local args = {
    WidgetBP = self.WidgetBP.UMG_MainMenu_Bg,
    AnimationName = "Normal_In"
  }
  self:PlayUserWidgetAnimation(args)
end

function c_UMG_MainMenu:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("WorldLevelTips", 1010100003)
  self:SetWidgetLuaBindingLocalizedText("SText_GetAwayFromStack", 1010300258)
end

function c_UMG_MainMenu:OnHidden()
  self.bOpened = false
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.LastLeaveNavigationItemId = _SP.UIManager:GetCurrentNavigationItemID()
  if self.bNavigatingRightCorner == true then
    self.LastRightCornerNavigationItemId = self.LastLeaveNavigationItemId
  end
  self:StopUserWidgetAnimation(self.WidgetBP.UMG_MainMenu_Bg, "Normal_In")
end

function c_UMG_MainMenu:OnPlayCommonOutAnimEnd()
  self:UnRegisterAllRedDotWidget()
  if self.CommonAnimationHandleID then
    self:UnRegisterCommonOutAnimationEndDelegate(self.CommonAnimationHandleID)
    self.CommonAnimationHandleID = nil
  end
end

function c_UMG_MainMenu:InitTime()
  if self.GameBigWorldTimeModule then
    local time = self.GameBigWorldTimeModule:GetCurrentGameTime()
    self:UpdateTime(time)
  end
end

function c_UMG_MainMenu:UpdateTime(newTime)
  if not newTime then
    return
  end
  if newTime < 0 or newTime >= 1440 then
    return
  end
  local hour = newTime // 60
  local min = newTime % 60
  local timeStr = string.format("%d:%02d", hour, min)
  self:SetWidgetLuaBindingValue("BigWorldTime", timeStr)
end

function c_UMG_MainMenu:InitMainCharacterImage()
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailModule then
    _SP.Logger.LogWarn("c_UMG_MainMenu:InitMainCharacterImage PlayerDetailModule is nil")
    return
  end
  local playerInfo = _SP.NetWork:GetPlayerInfo()
  if not playerInfo then
    _SP.Logger.LogWarn("c_UMG_MainMenu:InitMainCharacterImage playerInfo is nil")
    return
  end
  local gender = playerInfo.gender
  local activeIndex = gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and 1 or 0
  self:SetWidgetLuaBindingValue("Switcher_Protagonist_ActiveWidgetIndex", activeIndex)
end

function c_UMG_MainMenu:InitButtonInfos()
  local LeftButtonInfos, RightButtonInfos, TopButtonInfos = self.ParentSubModule.LeftButtonInfos or {}, self.ParentSubModule.RightButtonInfos or {}, self.ParentSubModule.TopButtonInfos or {}
  LeftButtonInfos = self:CheckUnlockButtonInfos(LeftButtonInfos)
  RightButtonInfos = self:CheckUnlockButtonInfos(RightButtonInfos)
  TopButtonInfos = self:CheckUnlockButtonInfos(TopButtonInfos)
  LeftButtonInfos = self:ResortButtonInfos(LeftButtonInfos)
  RightButtonInfos = self:ResortButtonInfos(RightButtonInfos)
  TopButtonInfos = self:ResortButtonInfos(TopButtonInfos)
  self:SetLeftButtonDatas(LeftButtonInfos)
  self:SetRightButtonDatas(RightButtonInfos)
  self:SetTopButtonDatas(TopButtonInfos)
end

function c_UMG_MainMenu:CheckUnlockButtonInfos(ButtonInfos)
  local EnableButtons = {}
  for k, ButtonInfo in ipairs(ButtonInfos) do
    if ButtonInfo.JumpID then
      local bInUnlockMainModule = _SP.SystemFunctionController:IsSystemJumpValid(ButtonInfo.JumpID)
      if bInUnlockMainModule then
        local isUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(ButtonInfo.JumpID)
        if isUnlock then
          EnableButtons[#EnableButtons + 1] = ButtonInfo
        end
        _SP.Logger.LogFormat("c_UMG_MainMenu:CheckUnlockButtonInfos : JumpID %s isUnlock = %s", tostring(ButtonInfo.JumpID), tostring(isUnlock))
      end
    elseif ButtonInfo.FucKey and ButtonInfo.FucKey == "exit" then
      EnableButtons[#EnableButtons + 1] = ButtonInfo
      _SP.Logger.LogFormat("c_UMG_MainMenu:CheckUnlockButtonInfos : exit is Always Unlock")
    end
  end
  return EnableButtons
end

function c_UMG_MainMenu:ResortButtonInfos(ButtonInfos)
  local resortedButtonInfos = {}
  for _, ButtonInfo in ipairs(ButtonInfos) do
    resortedButtonInfos[#resortedButtonInfos + 1] = ButtonInfo
  end
  table.sort(resortedButtonInfos, function(a, b)
    return a.Priority < b.Priority
  end)
  return resortedButtonInfos
end

function c_UMG_MainMenu:SetLeftButtonDatas(ButtonInfos)
  _SP.Logger.Log("c_UMG_MainMenu:SetLeftButtonDatas :")
  for i = 1, 9 do
    local ButtonInfo = ButtonInfos[i]
    if ButtonInfo then
      self.WidgetBP["Button_Left_" .. i]:SetIsEnabled(true)
      self:SetWidgetLuaBindingValue("Opac_Left_" .. tostring(i), 1)
      self:SetWidgetLuaBindingValue("Visibility_Left_" .. tostring(i), UE.ESlateVisibility.Visible)
      self.LeftButtonIndex2Name[i] = ButtonInfo.JumpID or ButtonInfo.FucKey
      if ButtonInfo.TransID then
        self:SetWidgetLuaBindingLocalizedText("Name_Left_" .. tostring(i), ButtonInfo.TransID)
      else
        self:SetWidgetLuaBindingValue("Name_Left_" .. tostring(i), "")
      end
      local IconPath = 1 == ButtonInfo.hasDoubleIcon and table.concat({
        self.IconPath,
        ButtonInfo.IconName,
        "_03.",
        ButtonInfo.IconName,
        "_03"
      }) or table.concat({
        self.IconPath,
        ButtonInfo.IconName,
        "_01.",
        ButtonInfo.IconName,
        "_01"
      })
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadButtonIcon, 1, i)
      self:RegisterRedDotWidgetToRedDotModule(ButtonInfo.RedDotID, self.WidgetBP["RedDot_Left_" .. i])
    else
      self.WidgetBP["Button_Left_" .. i]:SetIsEnabled(false)
      self:SetWidgetLuaBindingValue("Opac_Left_" .. tostring(i), 0)
    end
  end
end

function c_UMG_MainMenu:_getWidget(ButtonTable, WidgetBaseName, JumpID)
  for Index, v in pairs(ButtonTable) do
    if v == JumpID then
      return self.WidgetBP[WidgetBaseName .. Index]
    end
  end
  return nil
end

function c_UMG_MainMenu:GetWidgetByJumpID(JumpID)
  local tbl = {
    {
      self.LeftButtonIndex2Name,
      "Button_Left_"
    },
    {
      self.RightButtonIndex2Name,
      "Button_Right_"
    },
    {
      self.TopButtonIndex2Name,
      "Button_Top_"
    }
  }
  for _, value in pairs(tbl) do
    local widget = self:_getWidget(value[1], value[2], JumpID)
    if widget then
      return widget
    end
  end
  _SP.Logger.Log("c_UMG_MainMenu:GetWidgetByJumpID(%s)%s", tostring(JumpID))
  return nil
end

function c_UMG_MainMenu:SetRightButtonDatas(ButtonInfos)
  _SP.Logger.Log("c_UMG_MainMenu:SetRightButtonDatas :")
  for i = 1, 10 do
    local ButtonInfo = ButtonInfos[i]
    if ButtonInfo then
      self.WidgetBP["Button_Right_" .. i]:SetIsEnabled(true)
      self:SetWidgetLuaBindingValue("Opac_Right_" .. tostring(i), 1)
      self:SetWidgetLuaBindingValue("Visibility_Right_" .. tostring(i), UE.ESlateVisibility.Visible)
      self.RightButtonIndex2Name[i] = ButtonInfo.JumpID or ButtonInfo.FucKey
      if ButtonInfo.TransID then
        self:SetWidgetLuaBindingLocalizedText("Name_Right_" .. tostring(i), ButtonInfo.TransID)
      else
        self:SetWidgetLuaBindingValue("Name_Right_" .. tostring(i), "")
      end
      local IconPath = table.concat({
        self.IconPath,
        ButtonInfo.IconName,
        "_01.",
        ButtonInfo.IconName,
        "_01"
      })
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadButtonIcon, 2, i)
      self:RegisterRedDotWidgetToRedDotModule(ButtonInfo.RedDotID, self.WidgetBP["RedDot_Right_" .. i])
    else
      self.WidgetBP["Button_Right_" .. i]:SetIsEnabled(false)
      self:SetWidgetLuaBindingValue("Opac_Right_" .. tostring(i), 0)
    end
  end
end

function c_UMG_MainMenu:SetTopButtonDatas(ButtonInfos)
  _SP.Logger.Log("c_UMG_MainMenu:SetTopButtonDatas :")
  local ExitButtonInfoIndex
  for i = 1, 6 do
    local ButtonInfo = ButtonInfos[i]
    if ButtonInfo then
      if ButtonInfo.FucKey == "exit" then
        ExitButtonInfoIndex = i
        self:SetWidgetLuaBindingValue("Visibility_Top_" .. tostring(i), UE.ESlateVisibility.Collapsed)
      else
        self:SetWidgetLuaBindingValue("Visibility_Top_" .. tostring(i), UE.ESlateVisibility.Visible)
        self.TopButtonIndex2Name[i] = ButtonInfo.JumpID or ButtonInfo.FucKey
        local IconPath = table.concat({
          self.IconPath,
          ButtonInfo.IconName,
          ".",
          ButtonInfo.IconName
        })
        local HoverIconPath = table.concat({
          self.IconPath,
          ButtonInfo.IconName,
          "_hover.",
          ButtonInfo.IconName,
          "_hover"
        })
        self.IconLoader:LoadIcon(IconPath, self, self.OnLoadButtonIcon, 3, i)
        self.IconLoader:LoadIcon(HoverIconPath, self, self.OnLoadButtonIcon, 6, i)
        self:RegisterRedDotWidgetToRedDotModule(ButtonInfo.RedDotID, self.WidgetBP["RedDot_Top_" .. i])
      end
    else
      self:SetWidgetLuaBindingValue("Visibility_Top_" .. tostring(i), UE.ESlateVisibility.Collapsed)
    end
  end
  if ExitButtonInfoIndex then
    local i = 6
    local ButtonInfo = ButtonInfos[ExitButtonInfoIndex]
    self:SetWidgetLuaBindingValue("Visibility_Top_" .. tostring(i), UE.ESlateVisibility.Visible)
    self.TopButtonIndex2Name[i] = ButtonInfo.JumpID or ButtonInfo.FucKey
    local IconPath = table.concat({
      self.IconPath,
      ButtonInfo.IconName,
      ".",
      ButtonInfo.IconName
    })
    local HoverIconPath = table.concat({
      self.IconPath,
      ButtonInfo.IconName,
      "_hover.",
      ButtonInfo.IconName,
      "_hover"
    })
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadButtonIcon, 3, i)
    self.IconLoader:LoadIcon(HoverIconPath, self, self.OnLoadButtonIcon, 6, i)
  end
end

function c_UMG_MainMenu:OnLoadButtonIcon(Texture, Area, Index)
  if 1 == Area then
    self.WidgetBP["Image_Icon_Left_" .. Index]:SetBrushFromTexture(Texture)
  elseif 2 == Area then
    self.WidgetBP["Image_Icon_Right_" .. Index]:SetBrushFromTexture(Texture)
  elseif 3 == Area then
    self.WidgetBP["Image_Icon_Top_" .. Index]:SetBrushFromTexture(Texture)
  elseif 6 == Area then
    self.WidgetBP["Image_Hover_Icon_Top_" .. Index]:SetBrushFromTexture(Texture)
  else
    _SP.Logger.LogWarn("c_UMG_MainMenu:OnLoadButtonIcon Area is wrong value: %s", tostring(Area))
  end
end

function c_UMG_MainMenu:ShowToast()
  if not self.PopupSystem then
    return
  end
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1000012137)
end

function c_UMG_MainMenu:UpdatePlayName()
  local playerInfo = _SP.NetWork:GetPlayerInfo()
  local playName, playUID = "Player", "UID:"
  if playerInfo then
    playName = playerInfo.role_name
    playUID = "UID:" .. playerInfo.role_id
  end
  self:SetWidgetLuaBindingValue("PlayerName", playName)
  self:SetWidgetLuaBindingValue("PlayerUID", playUID)
end

function c_UMG_MainMenu:UpdatePlayerIcon()
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local MainRoleID = PlayerDetailModule:GetCurrentMainCharacterID()
  _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(MainRoleID, self, self.OnLoadMaterialIcon, self.WidgetBP.Image_PlayerHead, "BaseTexture")
end

function c_UMG_MainMenu:UpdateLevel()
  local level, exp = _SP.NetWork:GetPlayerTeamLevel()
  local levelStr = string.format("%s %s", _SP.MultiLanguageManager:GetLanguageTransData(1900999045), level)
  self:SetWidgetLuaBindingValue("Level", levelStr)
  self:SetWidgetLuaBindingValue("NowExp", tostring(exp))
  local maxExp = self:GetExpMaxByLevel(level)
  local IsMaxLevel = self:IsMaxLevel(level)
  self:SetWidgetLuaBindingValue("LevelMaxVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if maxExp and not IsMaxLevel then
    self:SetWidgetLuaBindingValue("MaxExp", tostring(maxExp))
    self:SetWidgetLuaBindingValue("Exp", exp / maxExp)
  else
    self:SetWidgetLuaBindingValue("Exp", 1)
    self:SetWidgetLuaBindingLocalizedText("MaxExp", 1900999046)
    self:SetWidgetLuaBindingValue("LevelMaxVisibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_MainMenu:UpdateWorldLevel()
  local worldLevel = _SP.NetWork:GetWorldLevelMax()
  self:SetWidgetLuaBindingValue("WorldLevel", tostring(worldLevel))
end

function c_UMG_MainMenu:GetExpMaxByLevel(ExpLevel)
  local TeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, ExpLevel)
  if TeamLevelInfo then
    return TeamLevelInfo.require_team_exp
  else
    _SP.Logger.LogCfgError("P_TeamLevelTable", ExpLevel, nil, "c_UMG_MiddleUpPop_AdventureLevelUp_Mobile:GetExpMaxByLevel  TeamLevelTable cannot get Info By team_level:%s ", ExpLevel)
    return nil
  end
end

function c_UMG_MainMenu:IsMaxLevel(ExpLevel)
  local NextTeamLevel = ExpLevel + 1
  local NextTeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, NextTeamLevel)
  return nil == NextTeamLevelInfo
end

function c_UMG_MainMenu:OnExitKeyExecute()
  self.bExitFromKey = true
  self:Button_Close_OnButtonClicked()
  return true
end

function c_UMG_MainMenu:Button_Close_OnButtonClicked()
  self.ParentSubModule:CloseMainMenu()
end

function c_UMG_MainMenu:Button_Exit_OnButtonClicked()
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010100002)
  args.isNotShowClose = true
  args.confirmCallBack = self.Exit
  args.cancelCallBack = self.OnClickCancel
  args.luaObject = self
  self.PopupSystem:OnOpenDialog(args)
end

function c_UMG_MainMenu:Exit()
  self:ReportButtonClick("exit")
  self.ParentSubModule:RequestBackToStartUp()
end

function c_UMG_MainMenu:OnClickCancel()
  return
end

function c_UMG_MainMenu:Button_GetAwayFromStack_OnButtonClicked()
  self:ReportGetAwayFromStuckClick()
  self.ParentSubModule:RequestGetAwayFromStuck()
end

function c_UMG_MainMenu:Button_Explain_OnButtonClicked()
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  local FeatureKey = "WorldLevelRule"
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo(FeatureKey)
  end
end

function c_UMG_MainMenu:OnBtnAwayHovered()
  self:SetWidgetLuaBindingValue("Vis_GetAwayFromStack_Hover", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_MainMenu:OnBtnAwayUnHovered()
  self:SetWidgetLuaBindingValue("Vis_GetAwayFromStack_Hover", UE.ESlateVisibility.Collapsed)
end

function c_UMG_MainMenu:SetTopButtonHoverStyle(index, value)
  if not self.TopButtonStyleValue[index] then
    self.TopButtonStyleValue[index] = 0
  end
  self.TopButtonStyleValue[index] = self.TopButtonStyleValue[index] + value
  if 0 ~= self.TopButtonStyleValue[index] // 10 then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Top_" .. index, 0)
    return
  end
  if 0 ~= self.TopButtonStyleValue[index] % 10 then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Top_" .. index, 1)
    self:UpdateTopButtonGamepadFocus(index, true)
    return
  end
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Top_" .. index, 0)
  self:UpdateTopButtonGamepadFocus(index, false)
end

function c_UMG_MainMenu:UpdateTopButtonGamepadFocus(Index, bVisible)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if bVisible then
      self:SetWidgetLuaBindingValue("Visibility_Top_Focus_" .. Index, UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("Visibility_Top_Focus_" .. Index, UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainMenu:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    if self.bNavigatingRightCorner and self.LastRightCornerNavigationItemId then
      self:SetWidgetLuaBindingValue("Visibility_Top_Img_Focus", UE.ESlateVisibility.SelfHitTestInvisible)
      if -1 == self.LastRightCornerNavigationItemId then
        self.bNavigatingRightCorner = false
        self.LastRightCornerNavigationItemId = nil
      else
        _SP.UIManager:NavigationToItem(self.LastRightCornerNavigationItemId)
      end
    end
  else
    self:SetWidgetLuaBindingValue("Visibility_Top_Focus_1", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Visibility_Top_Focus_2", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Visibility_Top_Focus_3", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Visibility_Top_Focus_4", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Visibility_Top_Focus_5", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Visibility_Top_Img_Focus", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_MainMenu:RegisterRedDotWidgetToRedDotModule(RedDotConfigType, RedDotWidget)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = RedDotUIModule:RegisterRedDotWidget(RedDotConfigType, RedDotWidget)
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    if RedDotConfigType == RedDotClientConfigType.MainMenu_Bag then
      self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.MainMenu_Bag_Time, RedDotWidget)
    end
  end
end

function c_UMG_MainMenu:UnRegisterAllRedDotWidget()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  for i = 1, #self.RedDotWidgetRegisterIDList do
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDList[i])
  end
  self.RedDotWidgetRegisterIDList = {}
end

function c_UMG_MainMenu:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

return c_UMG_MainMenu
