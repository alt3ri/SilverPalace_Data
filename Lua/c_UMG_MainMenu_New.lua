local c_UMG_MainMenu_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainMenu_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_WorldLevelTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_WorldLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExplainRichText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_PlayerLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_NowExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_MaxExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_Exp_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_23_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Point_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if self.GameBigWorldTimeModule then
    self.TimeChangeListener = self.GameBigWorldTimeModule:RegisterGameTimeChange(self, self.UpdateTime)
  end
  self.SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  if not self.SystemFunctionControllerModule then
    _SP.Logger.LogError("c_UMG_MainMenu_New:OnInitialize SystemFunctionControllerModule is nil")
    return
  end
  self.OnButtonClicked_Map = {}
  self.btnPagePointBinds = {}
  self.btnListBinds = {}
  self.btnTopListBinds = {}
  self.bOpened = false
  self.InputDeviceChangedHandle = nil
  self.PageRedDotWidgetRegisterIDList = {}
  self.TopRedDotWidgetRegisterIDList = {}
  local PathInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuPathTable)
  self.IconPath = PathInfos[1].IconPath
  self.IconPathNew = PathInfos[4].IconPath
  if not self.IconPath or not self.IconPathNew then
    _SP.Logger.LogCfgError("C_MainMenuPathTable", nil, nil, "c_UMG_MainMenu_New:InitButtonInfos MainMenuPathTable[1].IconPath is nil")
    return
  end
  self:RegisterListDelegate()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_MainMenu_New:OnUnInitialize()
  if self.GameBigWorldTimeModule and self.TimeChangeListener then
    self.GameBigWorldTimeModule:UnregisterGameTimeChange(self.TimeChangeListener)
    self.TimeChangeListener = nil
  end
  self:UnRegisterListDelegate()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:UnRegisterAllRedDotWidget()
end

function c_UMG_MainMenu_New:RegisterListDelegate()
  self.PagePointListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Point.BP_OnEntryInitialized, self, self.OnEntryPagePointInitialized)
  self.PegePointListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Point.BP_OnEntryReleased, self, self.OnEntryPagePointReleased)
  self.ButtonListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Entrance.BP_OnEntryInitialized, self, self.OnEntryButtonInitialized)
  self.ButtonListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Entrance.BP_OnEntryReleased, self, self.OnEntryButtonReleased)
  self.ButtonListFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Entrance.BP_OnListInitFinished, self, self.OnEntryButtonFinished)
  self.TopButtonListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Top.BP_OnEntryInitialized, self, self.OnEntryTopButtonInitialized)
  self.TopButtonListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Top.BP_OnEntryReleased, self, self.OnEntryTopButtonReleased)
end

function c_UMG_MainMenu_New:UnRegisterListDelegate()
  if self.PagePointListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PagePointListHandle)
    self.PagePointListHandle = nil
  end
  if self.PegePointListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PegePointListReleasedHandle)
    self.PegePointListReleasedHandle = nil
  end
  if self.ButtonListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ButtonListHandle)
    self.ButtonListHandle = nil
  end
  if self.ButtonListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ButtonListReleasedHandle)
    self.ButtonListReleasedHandle = nil
  end
  if self.ButtonListFinishHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ButtonListFinishHandle)
    self.ButtonListFinishHandle = nil
  end
  if self.TopButtonListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TopButtonListHandle)
    self.TopButtonListHandle = nil
  end
  if self.TopButtonListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TopButtonListReleasedHandle)
    self.TopButtonListReleasedHandle = nil
  end
  self:ClearBtnBinds()
end

function c_UMG_MainMenu_New:ClearBtnBinds()
  for k, v in pairs(self.btnPagePointBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnPagePointBinds = {}
  for k, v in pairs(self.btnListBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnListBinds = {}
  for k, v in pairs(self.btnTopListBinds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    v = nil
  end
  self.btnTopListBinds = {}
end

function c_UMG_MainMenu_New:OnShow()
  self.bOpened = true
  self:InitStaticTrans()
  self:InitTime()
  self:InitButtonInfos()
  self:UpdatePlayName()
  self:UpdatePlayerIcon()
  self:UpdateLevel()
  self:UpdateWorldLevel()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.CommonAnimationHandleID = self:RegisterCommonOutAnimationEndDelegate(self, self.OnPlayCommonOutAnimEnd)
end

function c_UMG_MainMenu_New:OnHidden()
  self.bOpened = false
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_MainMenu_New:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("TextBlock_WorldLevelTips_Text", 1010100003)
  self.WidgetBP.Btn_GetAwayFromStack:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1010300258))
end

function c_UMG_MainMenu_New:OnPlayCommonOutAnimEnd()
  self:UnRegisterAllRedDotWidget()
  if self.CommonAnimationHandleID then
    self:UnRegisterCommonOutAnimationEndDelegate(self.CommonAnimationHandleID)
    self.CommonAnimationHandleID = nil
  end
end

function c_UMG_MainMenu_New:InitTime()
  if self.GameBigWorldTimeModule then
    local time = self.GameBigWorldTimeModule:GetCurrentGameTime()
    self:UpdateTime(time)
  end
end

function c_UMG_MainMenu_New:UpdateTime(newTime)
  if not newTime then
    return
  end
  if newTime < 0 or newTime >= 1440 then
    return
  end
  local hour = newTime // 60
  local min = newTime % 60
  local timeStr = string.format("%d:%02d", hour, min)
  self:SetWidgetLuaBindingValue("TextBlock_Time_Text", timeStr)
end

function c_UMG_MainMenu_New:InitButtonInfos()
  local ListButtonInfos, TopButtonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuListTable), _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuTopTable)
  ListButtonInfos = self:CheckUnlockButtonInfos(ListButtonInfos)
  TopButtonInfos = self:CheckUnlockButtonInfos(TopButtonInfos)
  ListButtonInfos = self:ResortButtonInfos(ListButtonInfos)
  TopButtonInfos = self:ResortButtonInfos(TopButtonInfos)
  self:SetListButtonDatas(ListButtonInfos)
  self:SetTopButtonDatas(TopButtonInfos)
end

function c_UMG_MainMenu_New:CheckUnlockButtonInfos(ButtonInfos)
  local EnableButtons = {}
  for k, ButtonInfo in ipairs(ButtonInfos) do
    if ButtonInfo.JumpID then
      local bInUnlockMainModule = _SP.SystemFunctionController:IsSystemJumpValid(ButtonInfo.JumpID)
      if bInUnlockMainModule then
        local isUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(ButtonInfo.JumpID)
        if isUnlock then
          EnableButtons[#EnableButtons + 1] = ButtonInfo
        end
        _SP.Logger.LogFormat("c_UMG_MainMenu_New:CheckUnlockButtonInfos : JumpID %s isUnlock = %s", tostring(ButtonInfo.JumpID), tostring(isUnlock))
      end
    elseif ButtonInfo.FucKey and ButtonInfo.FucKey ~= "exit" then
      EnableButtons[#EnableButtons + 1] = ButtonInfo
      _SP.Logger.LogFormat("c_UMG_MainMenu_New:CheckUnlockButtonInfos : exit is Always Unlock")
    end
  end
  return EnableButtons
end

function c_UMG_MainMenu_New:ResortButtonInfos(ButtonInfos)
  local resortedButtonInfos = {}
  for _, ButtonInfo in ipairs(ButtonInfos) do
    resortedButtonInfos[#resortedButtonInfos + 1] = ButtonInfo
  end
  table.sort(resortedButtonInfos, function(a, b)
    return a.Priority < b.Priority
  end)
  return resortedButtonInfos
end

function c_UMG_MainMenu_New:SetListButtonDatas(ButtonInfos)
  _SP.Logger.Log("c_UMG_MainMenu_New:SetListButtonDatas :")
  self.PageButtonInfosList, self.PageNum, self.PageEntryList = self:_makeListButtonDatasStandard(ButtonInfos)
  self.SelectedPage = 0
  self:RefreshButtonList(1)
  self.WidgetBP.List_Point:BP_SetListItems(self.PageNum)
  if self.PageNum <= 1 then
    self:SetWidgetLuaBindingValue("List_Point_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Overlay_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Overlay_Right_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("List_Point_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Overlay_Left_Visibility", 1 == self.SelectedPage and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Overlay_Right_Visibility", self.SelectedPage == self.PageNum and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_MainMenu_New:_makeListButtonDatasStandard(ButtonInfos)
  local weight = 0
  local page = 1
  local pageButtonInfosList = {}
  local entryList = {}
  pageButtonInfosList[page] = {}
  entryList[page] = _SP.BaseType.TArray:new()
  for k, buttonInfo in pairs(ButtonInfos) do
    if buttonInfo.IsDoubleIcon then
      if 9 == weight % 10 then
        weight = weight + 1
      end
      weight = weight + 2
    else
      weight = weight + 1
    end
    if weight > 20 then
      weight = weight - 20
      page = page + 1
      pageButtonInfosList[page] = {}
      entryList[page] = _SP.BaseType.TArray:new()
    end
    pageButtonInfosList[page][#pageButtonInfosList[page] + 1] = buttonInfo
    entryList[page]:Add(buttonInfo.IsDoubleIcon and 0 or 1)
  end
  return pageButtonInfosList, page, entryList
end

function c_UMG_MainMenu_New:RefreshButtonList(pageIndex)
  if pageIndex > self.PageNum or pageIndex < 1 or pageIndex == self.SelectedPage then
    return
  end
  self.SelectedPage = pageIndex
  local entryList = self.PageEntryList[self.SelectedPage]
  self.WidgetBP.List_Entrance:SetEntryList(_SP.TypeConversion.toUETArray(entryList, _SP.TypeConversion.CppBaseType.int))
end

function c_UMG_MainMenu_New:RefreshPageList(pageIndex)
  if pageIndex == self.SelectedPage then
    return
  end
  local preWidget = self.WidgetBP.List_Point:GetEntryWidgetFromItem(self.SelectedPage - 1)
  if preWidget then
    preWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local curWidget = self.WidgetBP.List_Point:GetEntryWidgetFromItem(pageIndex - 1)
  if curWidget then
    curWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_MainMenu_New:SetTopButtonDatas(ButtonInfos)
  _SP.Logger.Log("c_UMG_MainMenu_New:SetTopButtonDatas :")
  self.TopButtonInfosList = ButtonInfos
  self.WidgetBP.List_Top:BP_SetListItems(#self.TopButtonInfosList)
end

function c_UMG_MainMenu_New:OnEntryPagePointInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    Widget.Panel_Select:SetVisibility(Index == self.SelectedPage and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if self.btnPagePointBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnPagePointBinds[Index])
    end
    self.btnPagePointBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Point.OnClicked, self, self.OnClickedPagePointButton, Index)
  end
end

function c_UMG_MainMenu_New:OnEntryPagePointReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.btnPagePointBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnPagePointBinds[Index])
    self.btnPagePointBinds[Index] = nil
  end
end

function c_UMG_MainMenu_New:OnClickedPagePointButton(DelegateID, Index)
  self:RefreshAfterChangePage(Index)
end

function c_UMG_MainMenu_New:OnEntryButtonInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local ButtonInfo = self.PageButtonInfosList[self.SelectedPage][Index]
    Widget.TextBlock_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ButtonInfo.TransID))
    local IconPath = table.concat({
      self.IconPathNew,
      ButtonInfo.IconName,
      ".",
      ButtonInfo.IconName
    })
    self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Entrance, Index, "Img_Entrance")
    self:RegisterRedDotWidgetToRedDotModule(ButtonInfo.RedDotID, Widget.RedDot, Index, "Page")
    if self.btnListBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnListBinds[Index])
    end
    self.btnListBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Entrance.OnClicked, self, self.OnClickedListButton, ButtonInfo.JumpID or ButtonInfo.FucKey)
  end
end

function c_UMG_MainMenu_New:OnEntryButtonReleased(DelegateID, Index, Widget)
  Index = Index + 1
  self:UnRegisterRedDotWidgetToRedDotModule(Index, "Page")
  if self.btnListBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnListBinds[Index])
    self.btnListBinds[Index] = nil
  end
end

function c_UMG_MainMenu_New:OnEntryButtonFinished()
  self.WidgetBP.List_Entrance:BP_SetSelectedItem(0)
end

function c_UMG_MainMenu_New:OnClickedListButton(DelegateID, Name)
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

function c_UMG_MainMenu_New:OnEntryTopButtonInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local ButtonInfo = self.TopButtonInfosList[Index]
    local IconPath = table.concat({
      self.IconPathNew,
      ButtonInfo.IconName,
      ".",
      ButtonInfo.IconName
    })
    local HoverIconPath = table.concat({
      self.IconPathNew,
      ButtonInfo.IconName,
      "_hover.",
      ButtonInfo.IconName,
      "_hover"
    })
    self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Top, Index, "Img_Normal")
    self.IconLoader:LoadIcon(HoverIconPath, self, self.OnListLoadIcon, self.WidgetBP.List_Top, Index, "Img_Hover")
    self:RegisterRedDotWidgetToRedDotModule(ButtonInfo.RedDotID, Widget.RedDot, Index, "Top")
    if self.btnTopListBinds[Index] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.btnTopListBinds[Index])
    end
    self.btnTopListBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Entrance.OnClicked, self, self.OnClickedTopButton, ButtonInfo.JumpID or ButtonInfo.FucKey)
  end
end

function c_UMG_MainMenu_New:OnEntryTopButtonReleased(DelegateID, Index, Widget)
  Index = Index + 1
  self:UnRegisterRedDotWidgetToRedDotModule(Index, "Top")
  if self.btnTopListBinds[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.btnTopListBinds[Index])
    self.btnTopListBinds[Index] = nil
  end
end

function c_UMG_MainMenu_New:OnClickedTopButton(DelegateID, Name)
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

function c_UMG_MainMenu_New:ShowToast()
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1000012137)
end

function c_UMG_MainMenu_New:UpdatePlayName()
  local playerInfo = _SP.NetWork:GetPlayerInfo()
  local playName, playUID = "Player", "UID:"
  if playerInfo then
    playName = playerInfo.role_name
    playUID = "UID:" .. playerInfo.role_id
  end
  self:SetWidgetLuaBindingValue("TextBlock_PlayerName_Text", playName)
end

function c_UMG_MainMenu_New:UpdatePlayerIcon()
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local MainRoleID = PlayerDetailModule:GetCurrentMainCharacterID()
  _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(MainRoleID, self, self.OnLoadMaterialIcon, self.WidgetBP.Image_PlayerHead, "BaseTexture")
end

function c_UMG_MainMenu_New:UpdateLevel()
  local level, exp = _SP.NetWork:GetPlayerTeamLevel()
  local levelStr = string.format("%s %s", _SP.MultiLanguageManager:GetLanguageTransData(1900999045), level)
  self:SetWidgetLuaBindingValue("TextBlock_PlayerLevel_Text", levelStr)
  local maxExp = self:GetExpMaxByLevel(level)
  local IsMaxLevel = self:IsMaxLevel(level)
  if maxExp and not IsMaxLevel then
    self:SetWidgetLuaBindingValue("TextBlock_NowExp_Text", tostring(exp))
    self:SetWidgetLuaBindingValue("TextBlock_23_Text", "/")
    self:SetWidgetLuaBindingValue("TextBlock_MaxExp_Text", tostring(maxExp))
    self:SetWidgetLuaBindingValue("ProgressBar_Exp_Percent", exp / maxExp)
  else
    self:SetWidgetLuaBindingValue("TextBlock_NowExp_Text", "")
    self:SetWidgetLuaBindingValue("TextBlock_23_Text", "")
    self:SetWidgetLuaBindingLocalizedText("TextBlock_MaxExp_Text", 1900999046)
    self:SetWidgetLuaBindingValue("ProgressBar_Exp_Percent", 1)
  end
end

function c_UMG_MainMenu_New:UpdateWorldLevel()
  local worldLevel = _SP.NetWork:GetWorldLevelMax()
  self:SetWidgetLuaBindingValue("TextBlock_WorldLevel_Text", tostring(worldLevel))
end

function c_UMG_MainMenu_New:GetExpMaxByLevel(ExpLevel)
  local TeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, ExpLevel)
  if TeamLevelInfo then
    return TeamLevelInfo.require_team_exp
  else
    _SP.Logger.LogCfgError("P_TeamLevelTable", ExpLevel, nil, "c_UMG_MiddleUpPop_AdventureLevelUp_Mobile:GetExpMaxByLevel  TeamLevelTable cannot get Info By team_level:%s ", ExpLevel)
    return nil
  end
end

function c_UMG_MainMenu_New:IsMaxLevel(ExpLevel)
  local NextTeamLevel = ExpLevel + 1
  local NextTeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, NextTeamLevel)
  return nil == NextTeamLevelInfo
end

function c_UMG_MainMenu_New:OnExitKeyExecute()
  self:Button_Close_OnButtonClicked()
  return true
end

function c_UMG_MainMenu_New:Button_Close_OnButtonClicked()
  self.ParentSubModule:CloseMainMenu()
end

function c_UMG_MainMenu_New:Button_Exit_OnButtonClicked()
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010100002)
  args.isNotShowClose = true
  args.confirmCallBack = self.Exit
  args.cancelCallBack = self.OnClickCancel
  args.luaObject = self
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
end

function c_UMG_MainMenu_New:Exit()
  self.ParentSubModule:RequestBackToStartUp()
end

function c_UMG_MainMenu_New:OnClickCancel()
  return
end

function c_UMG_MainMenu_New:BindEvent_Btn_GetAwayFromStack_ButtonClickedEvent()
  self.ParentSubModule:RequestGetAwayFromStuck()
end

function c_UMG_MainMenu_New:BindEvent_Btn_Information_ButtonClickedEvent()
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  local FeatureKey = "WorldLevelRule"
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo(FeatureKey)
  end
end

function c_UMG_MainMenu_New:BindEvent_Btn_Left_ButtonClickedEvent()
  if 1 == self.SelectedPage then
    return
  end
  local Index = self.SelectedPage - 1
  self:RefreshAfterChangePage(Index)
end

function c_UMG_MainMenu_New:BindEvent_Btn_Right_ButtonClickedEvent()
  if self.SelectedPage == self.PageNum then
    return
  end
  local Index = self.SelectedPage + 1
  self:RefreshAfterChangePage(Index)
end

function c_UMG_MainMenu_New:RefreshAfterChangePage(Index)
  self:RefreshPageList(Index)
  self:RefreshButtonList(Index)
  self:SetWidgetLuaBindingValue("Overlay_Left_Visibility", 1 == self.SelectedPage and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_Right_Visibility", self.SelectedPage == self.PageNum and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_MainMenu_New:OnCloseMenuKey()
  if self.bOpened then
    self.ParentSubModule:CloseMainMenu()
  end
end

function c_UMG_MainMenu_New:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self.WidgetBP.Btn_GetAwayFromStack.Image_Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.Btn_GetAwayFromStack.Image_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_MainMenu_New:RegisterRedDotWidgetToRedDotModule(RedDotConfigType, RedDotWidget, Index, Type)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    if "Page" == Type then
      if self.PageRedDotWidgetRegisterIDList[Index] then
        RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PageRedDotWidgetRegisterIDList[Index])
      end
      self.PageRedDotWidgetRegisterIDList[Index] = RedDotUIModule:RegisterRedDotWidget(RedDotConfigType, RedDotWidget)
    elseif "Top" == Type then
      if self.TopRedDotWidgetRegisterIDList[Index] then
        RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TopRedDotWidgetRegisterIDList[Index])
      end
      self.TopRedDotWidgetRegisterIDList[Index] = RedDotUIModule:RegisterRedDotWidget(RedDotConfigType, RedDotWidget)
    end
  end
end

function c_UMG_MainMenu_New:UnRegisterRedDotWidgetToRedDotModule(Index, Type)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  if "Page" == Type then
    if self.PageRedDotWidgetRegisterIDList[Index] then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PageRedDotWidgetRegisterIDList[Index])
    end
    self.PageRedDotWidgetRegisterIDList[Index] = nil
  elseif "Top" == Type then
    if self.TopRedDotWidgetRegisterIDList[Index] then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TopRedDotWidgetRegisterIDList[Index])
    end
    self.TopRedDotWidgetRegisterIDList[Index] = nil
  end
end

function c_UMG_MainMenu_New:UnRegisterAllRedDotWidget()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  for k, v in pairs(self.PageRedDotWidgetRegisterIDList) do
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(v)
  end
  self.PageRedDotWidgetRegisterIDList = {}
  for k, v in pairs(self.TopRedDotWidgetRegisterIDList) do
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(v)
  end
  self.TopRedDotWidgetRegisterIDList = {}
end

function c_UMG_MainMenu_New:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_MainMenu_New:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_MainMenu_New:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

return c_UMG_MainMenu_New
