local c_UMG_PhotoUI_SidePopup_L = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PhotoUI_SidePopup_L:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Set_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Discard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Discard_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PhotoModule = self:GetOtherSubModule("PhotoModule")
  if not self.PhotoModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnInitialize Can not find PhotoModule SubModule")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.TabReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryReleased, self, self.OnTabEntryReleased)
  self.TabClickBind = {}
  self.TabClickBind2 = {}
  self.TabClickBind3 = {}
  self.TabClickBind4 = {}
  self.TabClickBind5 = {}
  self.TabClickBind6 = {}
  self.TabInitHandle2 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_List_Content.BP_OnEntryInitialized, self, self.OnTabEntryInitialized2)
  self.TabReleasedHandle2 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_List_Content.BP_OnEntryReleased, self, self.OnTabEntryReleased2)
  self.TabFinishedHandle2 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CustomView_List_Content.BP_OnListInitFinished, self, self.OnTabEntryFinished2)
  self.SliderBind = {}
  self.BtnSelectedState = {}
  self.SwitchBtnClickHandle = {}
  self.BtnResetHandle = {}
  self.BindTab_TimeSlotItem = {}
  self:SetWidgetLuaBindingLocalizedText("Btn_Discard_Key_Console_WBPText", 1000001003)
  self.WidgetBP.Btn_Discard.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800049))
end

function c_UMG_PhotoUI_SidePopup_L:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  if self.TabReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle)
    self.TabReleasedHandle = nil
  end
  self.TabClickBind = nil
  self.TabClickBind2 = nil
  self.TabClickBind3 = nil
  self.TabClickBind4 = nil
  self.TabClickBind5 = nil
  self.TabClickBind6 = nil
  if self.TabInitHandle2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle2)
    self.TabInitHandle2 = nil
  end
  if self.TabReleasedHandle2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle2)
    self.TabReleasedHandle2 = nil
  end
  if self.TabFinishedHandle2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabFinishedHandle2)
    self.TabFinishedHandle2 = nil
  end
  self.SliderBind = nil
  self.BtnSelectedState = nil
  self.SwitchBtnClickHandle = nil
  self.BtnResetHandle = nil
  for _, v in pairs(self.BindTab_TimeSlotItem) do
    for _, vv in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(vv)
    end
  end
  self.BindTab_TimeSlotItem = nil
end

function c_UMG_PhotoUI_SidePopup_L:OnShow()
  if not self.PhotoModule then
    return
  end
  self.SelectPhotoCharacterChangedDelegateID = self.PhotoModule:RegisterOnSelectPhotoCharacterChanged(self, self.OnSelectPhotoCharacterChanged)
  self.PhotoSettingChangedDelegateID = self.PhotoModule:RegisterOnPhotoSettingChanged(self, self.OnPhotoSettingChanged)
  self.CurCharacterControlCharacterID = self.PhotoModule:GetSelectPhotoCharacter() or self.PhotoModule:GetPhotoMainCharacterID()
  _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnShow self.CurCharacterControlCharacterID : %s", tostring(self.CurCharacterControlCharacterID))
  local OriginalPhotoTabList = self.PhotoModule:GetPhotoTabList()
  self.PhotoTabList = {}
  if OriginalPhotoTabList and type(OriginalPhotoTabList) == "table" then
    self.PhotoTabList = OriginalPhotoTabList
  end
  if #self.PhotoTabList <= 0 then
    _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnShow PhotoTabList is empty")
    return
  end
  self.SelectTabIndex = -1
  self.WidgetBP.UniFallView_List:BP_SetListItems(#self.PhotoTabList)
  self:RefreshPhotoUIState()
  self._HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_PhotoUI_SidePopup_L:OnHidden()
  if self.PhotoModule then
    self.PhotoModule:ExitControllerMoveMode()
  end
  self:_TrackPhotoModelSetDone()
  self.CurCharacterControlCharacterID = nil
  for k, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind = {}
  for k, v in pairs(self.TabClickBind2) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind2 = {}
  for k, v in pairs(self.TabClickBind3) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind3 = {}
  for k, v in pairs(self.TabClickBind4) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind4 = {}
  for k, v in pairs(self.TabClickBind5) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind5 = {}
  for k, v in pairs(self.TabClickBind6) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.TabClickBind6 = {}
  for key, value in pairs(self.SliderBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value.OnValueChanged)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value.OnMouseCaptureEnd)
  end
  self.SliderBind = {}
  for _, v in pairs(self.BtnResetHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BtnResetHandle = {}
  for _, v in pairs(self.SwitchBtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.SwitchBtnClickHandle = {}
  for _, v in pairs(self.BindTab_TimeSlotItem) do
    for _, vv in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(vv)
    end
  end
  self.BindTab_TimeSlotItem = {}
  if self.TabInitHandle3 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle3)
    self.TabInitHandle3 = nil
  end
  if self.TabReleasedHandle3 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle3)
    self.TabReleasedHandle3 = nil
  end
  if self.TabInitHandle4 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle4)
    self.TabInitHandle4 = nil
  end
  if self.TabReleasedHandle4 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle4)
    self.TabReleasedHandle4 = nil
  end
  if self.TabInitHandle5 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle5)
    self.TabInitHandle5 = nil
  end
  if self.TabReleasedHandle5 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle5)
    self.TabReleasedHandle5 = nil
  end
  if self.TabInitHandle6 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle6)
    self.TabInitHandle6 = nil
  end
  if self.TabReleasedHandle6 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle6)
    self.TabReleasedHandle6 = nil
  end
  if self.TabInitHandle7 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle7)
    self.TabInitHandle7 = nil
  end
  if self.TabReleasedHandle7 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle7)
    self.TabReleasedHandle7 = nil
  end
  if self.TabInitHandle8 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle8)
    self.TabInitHandle8 = nil
  end
  if self.TabReleasedHandle8 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle8)
    self.TabReleasedHandle8 = nil
  end
  if self.TabFinishedHandle8 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabFinishedHandle8)
    self.TabFinishedHandle8 = nil
  end
  if self.TimeSlotItemAttachHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemAttachHandle)
    self.TimeSlotItemAttachHandle = nil
  end
  if self.TimeSlotItemAngleHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemAngleHandle)
    self.TimeSlotItemAngleHandle = nil
  end
  if self.TimeLeftClickBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TimeLeftClickBind)
    self.TimeLeftClickBind = nil
  end
  if self.TimeRightClickBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TimeRightClickBind)
    self.TimeRightClickBind = nil
  end
  if self.PhotoModule then
    if self.PhotoSettingChangedDelegateID then
      self.PhotoModule:UnRegisterOnPhotoSettingChanged(self.PhotoSettingChangedDelegateID)
      self.PhotoSettingChangedDelegateID = nil
    end
    if self.SelectPhotoCharacterChangedDelegateID then
      self.PhotoModule:UnRegisterOnSelectPhotoCharacterChanged(self.SelectPhotoCharacterChangedDelegateID)
      self.SelectPhotoCharacterChangedDelegateID = nil
    end
  end
  self:RefreshPhotoUIState()
  if self._HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._HandleInputDeviceChanged)
    self._HandleInputDeviceChanged = nil
  end
  if self.CharacterControlMoveModeClickBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterControlMoveModeClickBind)
    self.CharacterControlMoveModeClickBind = nil
  end
  if self.CharacterControlItemGamePadClicked_Left then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterControlItemGamePadClicked_Left)
    self.CharacterControlItemGamePadClicked_Left = nil
  end
  if self.CharacterControlItemGamePadClicked_Right then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterControlItemGamePadClicked_Right)
    self.CharacterControlItemGamePadClicked_Right = nil
  end
  self:RecoverMainUIState()
end

function c_UMG_PhotoUI_SidePopup_L:RefreshPhotoUIState()
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_Main")
  if LuaObject and LuaObject.OnInputDeviceChanged then
    LuaObject:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  end
end

function c_UMG_PhotoUI_SidePopup_L:RecoverMainUIState()
  local LuaObject = self.ViewModel:GetWidgetLuaObject("UMG_PhotoUI_Main")
  if LuaObject and LuaObject.RecoverMainUIState then
    LuaObject:RecoverMainUIState()
  end
end

function c_UMG_PhotoUI_SidePopup_L:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture, true)
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_PhotoUI_SidePopup_L:OnInputDeviceChanged(DeviceType)
  self.IsMoveMode = false
  self:ProcessCharacterControlMoveMode()
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized Widget is nil!")
    return
  end
  if not self.PhotoTabList[Index] then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized Index Error! Index: %s", tostring(Index))
    return
  end
  local TabID = self.PhotoTabList[Index]
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_PhotoTab, TabID)
  if not Config then
    _SP.Logger.LogCfgError("C_PhotoTab", TabID, nil, "c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized C_PhotoTab Config is nil, TabID=%s", tostring(TabID))
    return
  end
  self.IconLoader:LoadIcon(Config.TabIconPath, self, self.SetTextureAsset, Widget.Img_Icon)
  self.IconLoader:LoadIcon(Config.TabIconPath, self, self.SetTextureAsset, Widget.Img_Hover)
  self.IconLoader:LoadIcon(Config.TabIconPath, self, self.SetTextureAsset, Widget.Img_Select)
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
  self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabClick, Index, TabID, Config.SettingGroup)
  Widget.Img_Select:SetRenderOpacity(0)
  if -1 == self.SelectTabIndex and 1 == Index then
    self:OnTabClick(-1, Index, TabID, Config.SettingGroup)
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabClick(DelegateID, Index, TabID, SettingGroup)
  if self.SelectTabIndex == Index then
    return
  end
  local LastSelectTabIndex = self.SelectTabIndex
  self.SelectTabIndex = Index
  self.WidgetBP.UniFallView_List:BP_SetSelectedItem(self.SelectTabIndex - 1)
  local LastWidget = self.WidgetBP.UniFallView_List:GetEntryWidgetFromItem(LastSelectTabIndex - 1)
  if LastWidget then
    local args = {
      WidgetBP = LastWidget,
      AnimationName = "Select",
      AnimationParams = {PlayMode = 1}
    }
    self:PlayUserWidgetAnimation(args)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabClick LastWidget is nil! LastIndex: %s", tostring(LastSelectTabIndex))
  end
  local Widget = self.WidgetBP.UniFallView_List:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    local args = {
      WidgetBP = Widget,
      AnimationName = "Select",
      AnimationParams = {PlayMode = 0}
    }
    self:PlayUserWidgetAnimation(args)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabClick Widget is nil! Index: %s", tostring(Index))
  end
  self:SwitchPage(TabID, SettingGroup)
end

function c_UMG_PhotoUI_SidePopup_L:SwitchPage(TabID, SettingGroup)
  if TabID ~= _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterControl and self.PhotoModule then
    self.PhotoModule:ExitControllerMoveMode()
  end
  self.TabID = TabID
  self.WidgetBinding.Btn_Discard_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.Panel_Role:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Panel_Time:SetVisibility(UE.ESlateVisibility.Collapsed)
  _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:SwitchPage TabID=%s", tostring(TabID))
  if TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CameraSettings then
    self.SettingIDToIndex = {}
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 10, false, false, false, false, false)
    self:SetWidgetLuaBindingLocalizedText("Text_Set_Name_Text", 1011800039)
    if not SettingGroup or type(SettingGroup) ~= "table" then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage SettingGroup is nil! TabID=%s", tostring(TabID))
      return
    end
    local entryList = _SP.BaseType.TArray:new()
    self.SettingListIndex2ID = {}
    for i = 1, #SettingGroup do
      entryList:Add(0)
      self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = SettingGroup[i]
      local groupInfo = self.PhotoModule:GetSettingGroupById(SettingGroup[i])
      local SettingIds = groupInfo and groupInfo.Setting
      if SettingIds then
        for j = 1, #SettingIds do
          local SettingConfig = self.PhotoModule:GetSettingConfigById(SettingIds[j])
          if SettingConfig then
            self.SettingIDToIndex[SettingIds[j]] = #self.SettingListIndex2ID + 1
            if SettingConfig.ControlType == _SP.DataManager.DataEnumTypeConfig.EPhotoUIControlType.Slider then
              entryList:Add(1)
              self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = SettingIds[j]
            elseif SettingConfig.ControlType == _SP.DataManager.DataEnumTypeConfig.EPhotoUIControlType.Toggle then
              entryList:Add(2)
              self.SettingListIndex2ID[#self.SettingListIndex2ID + 1] = SettingIds[j]
            else
              _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage EPhotoUIControlType is valid! SettingID=%s ControlType=%s", tostring(SettingIds[j]), tostring(SettingConfig.ControlType))
            end
          else
            _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage SettingConfig is nil! SettingID=%s", tostring(SettingIds[j]))
          end
        end
      else
        _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage SettingIds is nil! SettingGroupID=%s", tostring(SettingGroup[i]))
      end
    end
    local entryListNum = #entryList
    if entryListNum <= 0 then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage entryListNum <= 0! TabID=%s", tostring(TabID))
      return
    end
    entryList = _SP.TypeConversion.toUETArray(entryList, _SP.TypeConversion.CppBaseType.int)
    self.WidgetBP.CustomView_List_Content:SetEntryList(entryList)
    self.WidgetBP.CustomView_List_Content:RegenerateAllEntries()
    local TargetFocusIndex = 2
    for i = 1, entryListNum do
      local settingId = self.SettingListIndex2ID[i]
      if 0 ~= entryList:Get(i) then
        local bEnable = self.PhotoModule:IsShowCameraSetting(settingId)
        self.WidgetBP.CustomView_List_Content:SetItemIsVisible(i - 1, bEnable)
        if not bEnable and i == TargetFocusIndex then
          TargetFocusIndex = TargetFocusIndex + 1
        end
      end
    end
    self.WidgetBP.CustomView_List_Content:ScrollToTop()
    self.WidgetBP.CustomView_List_Content:BP_SetSelectedItem(TargetFocusIndex - 1)
    _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:SwitchPage entryListNum=%s TargetFocusIndex=%s", tostring(entryListNum), tostring(TargetFocusIndex))
  elseif TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterGroupPhoto then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 10, false, false, false, false, false)
    self:SetWidgetLuaBindingLocalizedText("Text_Set_Name_Text", 1011800040)
    self.CharacterList = self.PhotoModule:GetCharacterList() or {}
    if #self.CharacterList <= 0 then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage CharacterList <= 0! TabID=%s", tostring(TabID))
      return
    end
    self.CharacterItemIDList = {}
    for i = 1, #self.CharacterList do
      local CharacterID = self.CharacterList[i]
      local CharacterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
      if CharacterConfig and CharacterConfig.ItemID then
        table.insert(self.CharacterItemIDList, CharacterConfig.ItemID)
      end
    end
    if #self.CharacterItemIDList ~= #self.CharacterList then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage CharacterItemIDList ~= CharacterList! TabID=%s", tostring(TabID))
      return
    end
    local entryList = _SP.BaseType.TArray:new()
    entryList:Add(0)
    entryList:Add(3)
    entryList = _SP.TypeConversion.toUETArray(entryList, _SP.TypeConversion.CppBaseType.int)
    self.WidgetBP.CustomView_List_Content:SetEntryList(entryList)
    self.WidgetBP.CustomView_List_Content:RegenerateAllEntries()
    self.WidgetBP.CustomView_List_Content:ScrollToTop()
    self.WidgetBP.CustomView_List_Content:BP_SetSelectedItem(1)
  elseif TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterControl then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 11, false, false, false, false, false)
    self:SetWidgetLuaBindingLocalizedText("Text_Set_Name_Text", 1011800042)
    self.CharacterList = self.PhotoModule:GetCharacterList() or {}
    if #self.CharacterList <= 0 then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage CharacterList <= 0! TabID=%s", tostring(TabID))
      return
    end
    self.CharacterItemIDList = {}
    for i = 1, #self.CharacterList do
      local CharacterID = self.CharacterList[i]
      local CharacterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
      if CharacterConfig and CharacterConfig.ItemID then
        table.insert(self.CharacterItemIDList, CharacterConfig.ItemID)
      end
    end
    if #self.CharacterItemIDList ~= #self.CharacterList then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage CharacterItemIDList ~= CharacterList! TabID=%s", tostring(TabID))
      return
    end
    self.CharacterListAddGroupPhoto = {}
    self.CharacterItemIDListAddGroupPhoto = {}
    for i = 1, #self.CharacterList do
      local CharacterID = self.CharacterList[i]
      local IsAdd = self.PhotoModule:IsAddGroupPhotoCharacter(CharacterID)
      if IsAdd then
        table.insert(self.CharacterListAddGroupPhoto, CharacterID)
        table.insert(self.CharacterItemIDListAddGroupPhoto, self.CharacterItemIDList[i])
      end
    end
    local entryList = _SP.BaseType.TArray:new()
    entryList:Add(0)
    entryList:Add(1)
    entryList:Add(0)
    entryList:Add(4)
    entryList:Add(0)
    entryList:Add(4)
    entryList = _SP.TypeConversion.toUETArray(entryList, _SP.TypeConversion.CppBaseType.int)
    self.WidgetBP.CustomView_List_Content:SetEntryList(entryList)
    self.WidgetBP.CustomView_List_Content:RegenerateAllEntries()
    self.WidgetBP.CustomView_List_Content:ScrollToTop()
    self.WidgetBP.CustomView_List_Content:BP_SetSelectedItem(1)
    if self.CharacterControlMoveModeClickBind then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterControlMoveModeClickBind)
      self.CharacterControlMoveModeClickBind = nil
    end
    self.CharacterControlMoveModeClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.GamePad_MoveModeClick.OnClicked, self, function()
      self.IsMoveMode = not self.IsMoveMode
      self:ProcessCharacterControlMoveMode()
    end)
    self.WidgetBP.Panel_Role:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UMG_InputPrompt_L:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001005))
    self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UMG_InputPrompt_R:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001006))
    if self.CharacterControlItemGamePadClicked_Left then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterControlItemGamePadClicked_Left)
      self.CharacterControlItemGamePadClicked_Left = nil
    end
    self.CharacterControlItemGamePadClicked_Left = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.GamePad_LClick.OnClicked, self, self.OnCharacterControlItemGamePadClicked, false)
    if self.CharacterControlItemGamePadClicked_Right then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.CharacterControlItemGamePadClicked_Right)
      self.CharacterControlItemGamePadClicked_Right = nil
    end
    self.CharacterControlItemGamePadClicked_Right = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.GamePad_RClick.OnClicked, self, self.OnCharacterControlItemGamePadClicked, true)
    if self.TabInitHandle4 then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle4)
      self.TabInitHandle4 = nil
    end
    if self.TabReleasedHandle4 then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle4)
      self.TabReleasedHandle4 = nil
    end
    self.TabInitHandle4 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item.BP_OnEntryInitialized, self, self.OnTabEntryInitialized4)
    self.TabReleasedHandle4 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item.BP_OnEntryReleased, self, self.OnTabEntryReleased4)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List, 1, false)
    self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item:BP_SetListItems(4)
  elseif TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.EnvironmentSettings then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 13, false, false, false, false, false)
    self.WidgetBinding.Btn_Discard_Visibility = UE.ESlateVisibility.HitTestInvisible
    self.WidgetBP.Btn_Discard:WBPSetDisable(true)
    self.WidgetBP.Panel_Time:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Text_Set_Name_Text", 1011800046)
    local entryList = _SP.BaseType.TArray:new()
    entryList:Add(0)
    entryList:Add(4)
    entryList = _SP.TypeConversion.toUETArray(entryList, _SP.TypeConversion.CppBaseType.int)
    self.WidgetBP.CustomView_List_Content:SetEntryList(entryList)
    self.WidgetBP.CustomView_List_Content:RegenerateAllEntries()
    self.WidgetBP.CustomView_List_Content:ScrollToTop()
    self.WidgetBP.CustomView_List_Content:BP_SetSelectedItem(1)
    self.WidgetBP.UMG_Common_Title_1.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800047))
    if self.TabInitHandle8 then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle8)
      self.TabInitHandle8 = nil
    end
    if self.TabReleasedHandle8 then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle8)
      self.TabReleasedHandle8 = nil
    end
    if self.TabFinishedHandle8 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabFinishedHandle8)
      self.TabFinishedHandle8 = nil
    end
    if self.TimeSlotItemAttachHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemAttachHandle)
      self.TimeSlotItemAttachHandle = nil
    end
    if self.TimeSlotItemAngleHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TimeSlotItemAngleHandle)
      self.TimeSlotItemAngleHandle = nil
    end
    self.TabInitHandle8 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Time.BP_OnEntryInitialized, self, self.OnTabEntryInitialized8)
    self.TabReleasedHandle8 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Time.BP_OnEntryReleased, self, self.OnTabEntryReleased8)
    self.TabFinishedHandle8 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Time.BP_OnListInitFinished, self, self.OnTabEntryFinished8)
    self.TimeSlotItemAttachHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Time.BP_OnItemAttached, self, self.OnTimeSlotItemAttached)
    self.TimeSlotItemAngleHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Time.BP_OnItemRotate, self, self.OnTimeSlotItemAngleChanged)
    local P_GameTimeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GameTimeTable) or {}
    local TimePeriodListLen = _SP.SPUtil.CountTableNum(P_GameTimeTable)
    if TimePeriodListLen <= 0 then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage P_GameTimeTable <= 0!")
      return
    end
    local GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
    if not GameBigWorldTime then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:SwitchPage - GameBigWorldTime is nil")
      return
    end
    self.CurrentGameTime = GameBigWorldTime:GetCurrentGameTime()
    self.CurrentGameWeather = GameBigWorldTime:GetCurrentGameWeather()
    self.CurrentGameTimePeriod = GameBigWorldTime:GetCurrentGameTimePeriod()
    self.CacheCurrentGameTime = self.CurrentGameTime
    self.CacheCurrentGameWeather = self.CurrentGameWeather
    self.CacheCurrentGameTimePeriod = self.CurrentGameTimePeriod
    self.WidgetBP.List_Time:BP_SetListItems(TimePeriodListLen)
    local GameTimePeriodName = self:GetGameTimePeriodName(self.CurrentGameTimePeriod)
    if GameTimePeriodName then
      self.WidgetBP.Text_Time:SetText(_SP.MultiLanguageManager:GetLanguageTransData(GameTimePeriodName))
    end
    local GameTimePeriodStartTime = self:GetGameTimePeriodStartTime(self.CurrentGameTimePeriod)
    if GameTimePeriodStartTime then
      self.WidgetBP.Text_Time_Num:SetText(tostring(GameTimePeriodStartTime))
    end
    self.WeatherList = GameBigWorldTime:GetPeriodWeather(self.CacheCurrentGameTimePeriod)
    self.WidgetBP.UMG_InputPrompt_L:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001007))
    self.WidgetBP.UMG_InputPrompt_R:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001008))
    if self.TimeLeftClickBind then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TimeLeftClickBind)
      self.TimeLeftClickBind = nil
    end
    self.TimeLeftClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.GamePad_LClick.OnClicked, self, function()
      local IndexN = self.CacheCurrentGameTimePeriod - 1
      if IndexN <= 0 then
        IndexN = TimePeriodListLen
      end
      self:HandleTimeBtnClick(0, IndexN)
    end)
    if self.TimeRightClickBind then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.TimeRightClickBind)
      self.TimeRightClickBind = nil
    end
    self.TimeRightClickBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.GamePad_RClick.OnClicked, self, function()
      local IndexN = self.CacheCurrentGameTimePeriod + 1
      if IndexN > TimePeriodListLen then
        IndexN = 1
      end
      self:HandleTimeBtnClick(0, IndexN)
    end)
  end
end

function c_UMG_PhotoUI_SidePopup_L:ForceSwitchPage()
  _SP.Logger.Log("c_UMG_PhotoUI_SidePopup_L:ForceSwitchPage TabID=%s", tostring(self.TabID))
  if self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CameraSettings then
    local TabID = self.TabID
    local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_PhotoTab, TabID)
    if not Config then
      _SP.Logger.LogCfgError("C_PhotoTab", TabID, nil, "c_UMG_PhotoUI_SidePopup_L:ForceSwitchPage C_PhotoTab Config is nil, TabID=%s", tostring(TabID))
      return
    end
    self:SwitchPage(self.TabID, Config.SettingGroup)
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 Widget is nil!")
    return
  end
  local SettingIndex = Index + 1
  local entryClassIndex = self.WidgetBP.CustomView_List_Content:GetEntryClassIndex(Index)
  if 0 == entryClassIndex then
    if self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CameraSettings then
      local groupId = self.SettingListIndex2ID[SettingIndex]
      local groupInfo = self.PhotoModule:GetSettingGroupById(groupId)
      if not groupInfo then
        return
      end
      local groupTitle = _SP.MultiLanguageManager:GetLanguageTransData(groupInfo.TransIndex)
      Widget.Text_Title:SetText(groupTitle)
    elseif self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterGroupPhoto then
      Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800041))
    elseif self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterControl then
      if 1 == SettingIndex then
        Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800043))
      elseif 3 == SettingIndex then
        Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800044))
      elseif 5 == SettingIndex then
        Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800045))
      end
    elseif self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.EnvironmentSettings and 1 == SettingIndex then
      Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800048))
    end
  elseif 1 == entryClassIndex then
    if self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CameraSettings then
      local settingId = self.SettingListIndex2ID[SettingIndex]
      local settingInfo = self.PhotoModule:GetSettingConfigById(settingId)
      if not settingInfo then
        return
      end
      _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 settingInfo=%s", _SP.TableToString(settingInfo))
      local Step = tonumber(settingInfo.Step) or 0.01
      local MinValue = tonumber(settingInfo.MinValue) or 0
      local MaxValue = tonumber(settingInfo.MaxValue) or 1
      local Value = self.PhotoModule:GetPhotoSettingValue(settingId) or 0
      local Percent = (Value - MinValue) / (MaxValue - MinValue)
      Widget.UMG_ProgressBar.ProgressBar_ChangeCount:SetPercent(Percent)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetMouseUseStep(true)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetValue(Value)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetStepSize(Step)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetMinValue(MinValue)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetMaxValue(MaxValue)
      Widget.Text_Name:SetText(UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(settingInfo.Name), string.format("%.1f", Value)))
      if self.SliderBind[settingId] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnValueChanged)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnMouseCaptureEnd)
        self.SliderBind[settingId] = nil
      end
      self.SliderBind[settingId] = {}
      self.SliderBind[settingId].OnValueChanged = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ProgressBar.Slider_ChangeCount.OnValueChanged, self, function()
        local CurrentValue = Widget.UMG_ProgressBar.Slider_ChangeCount:GetValue()
        local CurrentPercent = (CurrentValue - MinValue) / (MaxValue - MinValue)
        self.PhotoModule:SetPhotoSettingValue(settingId, CurrentValue)
        _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CameraSettings OnValueChanged CurrentValue=%s", tostring(CurrentValue))
      end)
      self.SliderBind[settingId].OnMouseCaptureEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ProgressBar.Slider_ChangeCount.OnMouseCaptureEnd, self, function()
        local CurrentValue = Widget.UMG_ProgressBar.Slider_ChangeCount:GetValue()
        local CurrentPercent = (CurrentValue - MinValue) / (MaxValue - MinValue)
        self.PhotoModule:SetPhotoSettingValue(settingId, CurrentValue)
        _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CameraSettings OnMouseCaptureEnd CurrentValue=%s", tostring(CurrentValue))
      end)
      if self.BtnResetHandle[settingId] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnResetHandle[settingId])
        self.BtnResetHandle[settingId] = nil
      end
      self.BtnResetHandle[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Rever.Btn_Click.OnClicked, self, function()
        self.PhotoModule:ResetPhotoSettingValue(settingId)
        _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CameraSettings BtnResetHandle settingId=%s", tostring(settingId))
      end)
    elseif self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterControl and 2 == SettingIndex then
      local tempGroupPhotoCharacterInfo = self.PhotoModule:GetGroupPhotoCharacterInfo(self.CurCharacterControlCharacterID)
      if not tempGroupPhotoCharacterInfo then
        _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 tempGroupPhotoCharacterInfo is nil! self.CurCharacterControlCharacterID=%s", tostring(self.CurCharacterControlCharacterID))
        return
      end
      Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011800033))
      local Step = 1
      local MinValue = -180
      local MaxValue = 180
      local Value = tempGroupPhotoCharacterInfo.Rotation or 0
      local Percent = (Value - MinValue) / (MaxValue - MinValue)
      Widget.UMG_ProgressBar.ProgressBar_ChangeCount:SetPercent(Percent)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetValue(Value)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetStepSize(Step)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetMinValue(MinValue)
      Widget.UMG_ProgressBar.Slider_ChangeCount:SetMaxValue(MaxValue)
      Widget.Text_Name:SetText(UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1011800033), string.format("%.1f", Value)))
      _SP.UIManager:SetNavigationContextId(Widget, 1, false)
      local settingId = Index
      if self.SliderBind[settingId] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnValueChanged)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SliderBind[settingId].OnMouseCaptureEnd)
        self.SliderBind[settingId] = nil
      end
      self.SliderBind[settingId] = {}
      self.SliderBind[settingId].OnValueChanged = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ProgressBar.Slider_ChangeCount.OnValueChanged, self, function()
        local CurrentValue = Widget.UMG_ProgressBar.Slider_ChangeCount:GetValue()
        local CurrentPercent = (CurrentValue - MinValue) / (MaxValue - MinValue)
        self.PhotoModule:RotateCharacter(self.CurCharacterControlCharacterID, CurrentValue / 180)
        Widget.UMG_ProgressBar.ProgressBar_ChangeCount:SetPercent(CurrentPercent)
        Widget.Text_Name:SetText(UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1011800033), string.format("%.1f", CurrentValue)))
        _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CharacterControl OnValueChanged CurrentValue=%s self.CurCharacterControlCharacterID=%s", tostring(CurrentValue), tostring(self.CurCharacterControlCharacterID))
      end)
      self.SliderBind[settingId].OnMouseCaptureEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ProgressBar.Slider_ChangeCount.OnMouseCaptureEnd, self, function()
        local CurrentValue = Widget.UMG_ProgressBar.Slider_ChangeCount:GetValue()
        local CurrentPercent = (CurrentValue - MinValue) / (MaxValue - MinValue)
        self.PhotoModule:RotateCharacter(self.CurCharacterControlCharacterID, CurrentValue / 180)
        Widget.Text_Name:SetText(UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1011800033), string.format("%.1f", CurrentValue)))
        Widget.UMG_ProgressBar.ProgressBar_ChangeCount:SetPercent(CurrentPercent)
        _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CharacterControl OnMouseCaptureEnd CurrentValue=%s self.CurCharacterControlCharacterID=%s", tostring(CurrentValue), tostring(self.CurCharacterControlCharacterID))
      end)
      if self.BtnResetHandle[settingId] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnResetHandle[settingId])
        self.BtnResetHandle[settingId] = nil
      end
      self.BtnResetHandle[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Rever.Btn_Click.OnClicked, self, function()
        local Value = 0
        local Percent = (Value - MinValue) / (MaxValue - MinValue)
        Widget.UMG_ProgressBar.ProgressBar_ChangeCount:SetPercent(Percent)
        Widget.UMG_ProgressBar.Slider_ChangeCount:SetValue(Value)
        Widget.Text_Name:SetText(UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1011800033), string.format("%.1f", Value)))
        self.PhotoModule:RotateCharacter(self.CurCharacterControlCharacterID, Value / 180)
        _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CharacterControl BtnResetHandle CurrentValue=%s self.CurCharacterControlCharacterID=%s", tostring(Value), tostring(self.CurCharacterControlCharacterID))
      end)
    end
    Widget.UMG_InputPrompt_L:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001007))
    Widget.UMG_InputPrompt_R:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001008))
    Widget.UMG_Rever.UMG_InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001003))
  elseif 2 == entryClassIndex then
    local settingId = self.SettingListIndex2ID[SettingIndex]
    local settingInfo = self.PhotoModule:GetSettingConfigById(settingId)
    if not settingInfo then
      return
    end
    _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 settingInfo=%s", _SP.TableToString(settingInfo))
    Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(settingInfo.Name))
    local Value = self.PhotoModule:GetPhotoSettingValue(settingId) or 0
    local IsOpen = 1 == Value
    Widget.UMG_Common_Btn_Switch:NativeSetActive(IsOpen)
    self.BtnSelectedState[settingId] = IsOpen
    if self.SwitchBtnClickHandle[settingId] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.SwitchBtnClickHandle[settingId])
      self.SwitchBtnClickHandle[settingId] = nil
    end
    self.SwitchBtnClickHandle[settingId] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Btn_Switch.ButtonClickedEvent, self, function()
      self.BtnSelectedState[settingId] = not self.BtnSelectedState[settingId]
      Widget.UMG_Common_Btn_Switch:NativeSetActive(self.BtnSelectedState[settingId])
      self.PhotoModule:SetPhotoSettingValue(settingId, self.BtnSelectedState[settingId] and 1 or 0)
      self:_TrackHideSettingToggle(settingId, self.BtnSelectedState[settingId])
    end)
  elseif 3 == entryClassIndex then
    if self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterGroupPhoto then
      if self.TabInitHandle3 then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle3)
        self.TabInitHandle3 = nil
      end
      if self.TabReleasedHandle3 then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle3)
        self.TabReleasedHandle3 = nil
      end
      self.TabInitHandle3 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnTabEntryInitialized3)
      self.TabReleasedHandle3 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnTabEntryReleased3)
      _SP.UIManager:SetNavigationContextId(Widget, 0, false)
      Widget.UniFallView_Item:BP_SetListItems(#self.CharacterItemIDList)
    elseif self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.EnvironmentSettings then
    end
  elseif 4 == entryClassIndex then
    if self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterControl then
      if 4 == SettingIndex then
        self.CharacterAnimationLisIndex = SettingIndex
        self.CharacterAnimationList = self.PhotoModule:GetCharacterAnimationList(self.CurCharacterControlCharacterID) or {}
        if #self.CharacterAnimationList <= 0 then
          _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CharacterAnimationList <= 0! self.CurCharacterControlCharacterID=%s", tostring(self.CurCharacterControlCharacterID))
          return
        end
        if self.TabInitHandle5 then
          _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle5)
          self.TabInitHandle5 = nil
        end
        if self.TabReleasedHandle5 then
          _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle5)
          self.TabReleasedHandle5 = nil
        end
        self.TabInitHandle5 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnTabEntryInitialized5)
        self.TabReleasedHandle5 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnTabEntryReleased5)
        Widget.UniFallView_Item:BP_SetListItems(#self.CharacterAnimationList)
      elseif 6 == SettingIndex then
        self.CharacterEmojiListIndex = SettingIndex
        self.CharacterEmojiList = self.PhotoModule:GetCharacterEmojiList(self.CurCharacterControlCharacterID) or {}
        if self.TabInitHandle6 then
          _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle6)
          self.TabInitHandle6 = nil
        end
        if self.TabReleasedHandle6 then
          _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle6)
          self.TabReleasedHandle6 = nil
        end
        self.TabInitHandle6 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnTabEntryInitialized6)
        self.TabReleasedHandle6 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnTabEntryReleased6)
        if #self.CharacterEmojiList <= 0 then
          _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 CharacterEmojiList <= 0! self.CurCharacterControlCharacterID=%s", tostring(self.CurCharacterControlCharacterID))
          Widget.UniFallView_Item:ClearItems()
          self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 1, false)
          self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 2, false)
          return
        else
          self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 1, true)
          self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 2, true)
          Widget.UniFallView_Item:BP_SetListItems(#self.CharacterEmojiList)
        end
      end
    elseif self.TabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.EnvironmentSettings and 2 == SettingIndex then
      if self.TabInitHandle7 then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle7)
        self.TabInitHandle7 = nil
      end
      if self.TabReleasedHandle7 then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle7)
        self.TabReleasedHandle7 = nil
      end
      self.TabInitHandle7 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnTabEntryInitialized7)
      self.TabReleasedHandle7 = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnTabEntryReleased7)
      local C_GameWeatherConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeatherConfig)
      if not C_GameWeatherConfigTable then
        _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 C_GameWeatherConfigTable is nil!")
        return
      end
      local C_GameWeatherConfigTableLen = _SP.SPUtil.CountTableNum(C_GameWeatherConfigTable)
      if C_GameWeatherConfigTableLen <= 0 then
        _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized2 C_GameWeatherConfigTableLen <= 0!")
        return
      end
      self.WeatherParentIndex = SettingIndex
      self.C_GameWeatherConfigTableLen = C_GameWeatherConfigTableLen
      Widget.UniFallView_Item:BP_SetListItems(C_GameWeatherConfigTableLen)
    end
  elseif 5 == entryClassIndex then
  end
end

function c_UMG_PhotoUI_SidePopup_L:GetGameTimePeriodName(GameTimePeriod)
  local P_GameTimeTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GameTimeTable, GameTimePeriod)
  if not P_GameTimeTableRow then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:GetGameTimePeriodName P_GameTimeTableRow is nil! GameTimePeriod: %s", tostring(GameTimePeriod))
    return nil
  end
  return P_GameTimeTableRow.Name
end

function c_UMG_PhotoUI_SidePopup_L:GetGameTimePeriodStartTime(GameTimePeriod)
  local P_GameTimeTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GameTimeTable, GameTimePeriod)
  if not P_GameTimeTableRow then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:GetGameTimePeriodStartTime P_GameTimeTableRow is nil! GameTimePeriod: %s", tostring(GameTimePeriod))
    return nil
  end
  return P_GameTimeTableRow.Start
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased2(DelegateID, Index, Widget)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryFinished2()
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized3(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized3 Widget is nil Index: %s", tostring(Index))
    return
  end
  if not self.CharacterList[Index] then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized3 self.CharacterList[Index] is nil Index: %s", tostring(Index))
    return
  end
  if not self.CharacterItemIDList[Index] then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized3 self.CharacterItemIDList[Index] is nil Index: %s", tostring(Index))
    return
  end
  local CharacterID = self.CharacterList[Index]
  local CharacterItemID = self.CharacterItemIDList[Index]
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, CharacterItemID, nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized3 \230\137\190\228\184\141\229\136\176 PlayerDetailDataModule")
    return
  end
  Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  local IsExistCharacter = PlayerDetailDataModule:IsCharacterUnlockByCharacterID(CharacterID)
  local ItemUIState
  if IsExistCharacter then
    local IsAdd = self.PhotoModule:IsAddGroupPhotoCharacter(CharacterID)
    if IsAdd then
      ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
      Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Slot_Marked:SetActiveByTag("Selected")
    else
      ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
    end
  else
    ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Forbidden
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, ItemUIState)
  Widget.ItemContent.Img_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
  if IsExistCharacter then
    local InstID = PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID) or 0
    local card_icon_path = PlayerDetailDataModule:GetCharacterHeadIcon(InstID) or nil
    if card_icon_path then
      self.IconLoader:LoadIcon(card_icon_path, self, self.SetTextureAsset, Widget.ItemContent.Img_Item)
    else
      _SP.Logger.LogCfgError("C_CharacterClientTable", self.CharacterID, "CardIcon", "c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized3 CardIcon path is nil")
    end
  else
    local card_icon_path = PlayerDetailDataModule:GetCharacterHeadIconFromTable(CharacterID) or nil
    if card_icon_path then
      self.IconLoader:LoadIcon(card_icon_path, self, self.SetTextureAsset, Widget.ItemContent.Img_Item)
    else
      _SP.Logger.LogCfgError("C_CharacterClientTable", self.CharacterID, "CardIcon", "c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized3 CardIconFromTable path is nil")
    end
  end
  Widget:WBPSetSelect(false)
  if self.TabClickBind2[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind2[Index])
    self.TabClickBind2[Index] = nil
  end
  self.TabClickBind2[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabClick2, Index, CharacterID, CharacterItemID, Widget)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased3(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind2[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind2[Index])
    self.TabClickBind2[Index] = nil
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabClick2(DelegateID, Index, CharacterID, CharacterItemID, Widget)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabClick2 \230\137\190\228\184\141\229\136\176 PlayerDetailDataModule")
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabClick2 \230\137\190\228\184\141\229\136\176 PopupModule")
    return
  end
  Widget:WBPSetSelect(false)
  local IsExistCharacter = PlayerDetailDataModule:IsCharacterUnlockByCharacterID(CharacterID)
  if not IsExistCharacter then
    PopupModule:ShowToastWidgetByID(1011800050, nil)
    return
  end
  if self.PhotoModule:IsAddGroupPhotoCharacter(CharacterID) then
    local BSuccess, Result = self.PhotoModule:RemoveGroupPhotoCharacter(CharacterID)
    if BSuccess then
      Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      local Popup = self:GetOtherSubModule("Popup")
      if Popup then
        local toastID = self.ParentSubModule.SubModuleConfig.PhotoCharacterToastID[Result]
        if nil ~= toastID then
          Popup:ShowToastWidgetByID(toastID, nil)
        end
      else
        _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabClick2 \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
      end
    end
  else
    local BSuccess, Result = self.PhotoModule:AddGroupPhotoCharacter(CharacterID)
    if BSuccess then
      Widget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Slot_Marked:SetActiveByTag("Selected")
    else
      local Popup = self:GetOtherSubModule("Popup")
      if Popup then
        local toastID = self.ParentSubModule.SubModuleConfig.PhotoCharacterToastID[Result]
        if nil ~= toastID then
          Popup:ShowToastWidgetByID(toastID, nil)
        end
      else
        _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabClick2 \230\137\190\228\184\141\229\136\176Popup\230\168\161\229\157\151")
      end
    end
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized4(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized4 Widget is nil Index: %s", tostring(Index))
    return
  end
  if self.TabClickBind3[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind3[Index])
    self.TabClickBind3[Index] = nil
  end
  if not self.CharacterItemIDListAddGroupPhoto[Index] or not self.CharacterListAddGroupPhoto[Index] then
    Widget:WBPSetSelect(false)
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, -1)
    return
  end
  local CharacterItemID = self.CharacterItemIDListAddGroupPhoto[Index]
  local CharacterID = self.CharacterListAddGroupPhoto[Index]
  Widget:WBPSetSelect(CharacterID == self.CurCharacterControlCharacterID)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, CharacterItemID, nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized4 \230\137\190\228\184\141\229\136\176 PlayerDetailDataModule")
    return
  end
  Widget.ItemContent.Img_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
  local InstID = PlayerDetailDataModule:GetInstIDByCharacterID(CharacterID) or 0
  local card_icon_path = PlayerDetailDataModule:GetCharacterHeadIcon(InstID) or nil
  if card_icon_path then
    self.IconLoader:LoadIcon(card_icon_path, self, self.SetTextureAsset, Widget.ItemContent.Img_Item)
  else
    _SP.Logger.LogCfgError("C_CharacterClientTable", self.CharacterID, "CardIcon", "c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized4 CardIcon path is nil")
  end
  self.TabClickBind3[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnCharacterControlItemClicked, Index, CharacterID, CharacterItemID, Widget)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased4(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind3[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind3[Index])
    self.TabClickBind3[Index] = nil
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnCharacterControlItemGamePadClicked(DelegateID, IsRight)
  if #self.CharacterListAddGroupPhoto <= 1 then
    return
  end
  local LastCharacterControlCharacterID = self.CurCharacterControlCharacterID
  local LastIndex = _SP.FindValueKeyInTbl(self.CharacterListAddGroupPhoto, LastCharacterControlCharacterID)
  if LastIndex then
    local LastWidget = self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item:GetEntryWidgetFromItem(LastIndex - 1)
    if LastWidget then
      LastWidget:WBPSetSelect(false)
    else
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabClick3 LastWidget is nil! LastIndex: %s", tostring(LastIndex))
    end
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnCharacterControlItemLClicked LastIndex is nil! LastCharacterControlCharacterID: %s", tostring(LastCharacterControlCharacterID))
    return
  end
  local NextIndex
  if IsRight then
    NextIndex = LastIndex + 1
    if NextIndex > #self.CharacterListAddGroupPhoto then
      NextIndex = 1
    end
  else
    NextIndex = LastIndex - 1
    if NextIndex < 1 then
      NextIndex = #self.CharacterListAddGroupPhoto
    end
  end
  local CharacterItemID = self.CharacterItemIDListAddGroupPhoto[NextIndex]
  if not CharacterItemID then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnCharacterControlItemGamePadClicked CharacterItemID is nil NextIndex: %s", tostring(NextIndex))
    return
  end
  local CharacterID = self.CharacterListAddGroupPhoto[NextIndex]
  if not CharacterID then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnCharacterControlItemGamePadClicked CharacterID is nil NextIndex: %s", tostring(NextIndex))
    return
  end
  local Widget = self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item:GetEntryWidgetFromItem(NextIndex - 1)
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnCharacterControlItemGamePadClicked Widget is nil NextIndex: %s", tostring(NextIndex))
    return
  end
  self:OnCharacterControlItemClicked(0, NextIndex, CharacterID, CharacterItemID, Widget)
end

function c_UMG_PhotoUI_SidePopup_L:OnCharacterControlItemClicked(DelegateID, Index, CharacterID, CharacterItemID, Widget)
  self:OnTabClick3(DelegateID, Index, CharacterID, CharacterItemID, Widget)
  if not self.PhotoModule then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnCharacterControlItemClicked PhotoModule is nil")
    return
  end
  local bFromGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self.IsMoveMode
  self.PhotoModule:SetSelectPhotoCharacter(CharacterID, bFromGamepad)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabClick3(DelegateID, Index, CharacterID, CharacterItemID, Widget)
  if CharacterID == self.CurCharacterControlCharacterID then
    return
  end
  Widget:WBPSetSelect(true)
  local LastCharacterControlCharacterID = self.CurCharacterControlCharacterID
  self.CurCharacterControlCharacterID = CharacterID
  self:FlushRotationOffset()
  self:FlushCharacterAnimation()
  self:FlushCharacterEmoji()
  _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabClick3 self.CurCharacterControlCharacterID : %s", tostring(self.CurCharacterControlCharacterID))
  local LastIndex = _SP.FindValueKeyInTbl(self.CharacterListAddGroupPhoto, LastCharacterControlCharacterID)
  if LastIndex then
    local LastWidget = self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item:GetEntryWidgetFromItem(LastIndex - 1)
    if LastWidget then
      LastWidget:WBPSetSelect(false)
    else
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabClick3 LastWidget is nil! LastIndex: %s", tostring(LastIndex))
    end
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabClick3 LastIndex is nil! LastCharacterControlCharacterID: %s", tostring(LastCharacterControlCharacterID))
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnSelectPhotoCharacterChanged(preCharacterID, curCharacterID)
  curCharacterID = curCharacterID or self.PhotoModule:GetPhotoMainCharacterID()
  if self.TabID ~= _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterControl then
    self.CurCharacterControlCharacterID = curCharacterID
    return
  end
  if not self.CharacterItemIDListAddGroupPhoto then
    return
  end
  if not self.CharacterListAddGroupPhoto then
    return
  end
  local index = _SP.FindValueKeyInTbl(self.CharacterListAddGroupPhoto, curCharacterID)
  if nil ~= index then
    local Widget = self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item:GetEntryWidgetFromItem(index - 1)
    local characterItemID = self.CharacterItemIDListAddGroupPhoto[index]
    self:OnTabClick3(-1, index, curCharacterID, characterItemID, Widget)
  end
end

function c_UMG_PhotoUI_SidePopup_L:FlushRotationOffset()
  local tempGroupPhotoCharacterInfo = self.PhotoModule:GetGroupPhotoCharacterInfo(self.CurCharacterControlCharacterID)
  if not tempGroupPhotoCharacterInfo then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:FlushRotationOffset tempGroupPhotoCharacterInfo is nil! self.CurCharacterControlCharacterID=%s", tostring(self.CurCharacterControlCharacterID))
    return
  end
  local Widget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(1)
  if Widget and Widget.UMG_ProgressBar then
    local Value = tempGroupPhotoCharacterInfo.Rotation or 0
    local MinValue = -1
    local MaxValue = 1
    local Percent = (Value - MinValue) / (MaxValue - MinValue)
    Widget.UMG_ProgressBar.ProgressBar_ChangeCount:SetPercent(Percent)
    Widget.UMG_ProgressBar.Slider_ChangeCount:SetValue(Value)
    Widget.Text_Name:SetText(UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1011800033), string.format("%.1f", Value)))
  end
end

function c_UMG_PhotoUI_SidePopup_L:FlushCharacterAnimation()
  self.CharacterAnimationList = self.PhotoModule:GetCharacterAnimationList(self.CurCharacterControlCharacterID) or {}
  if #self.CharacterAnimationList <= 0 then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:FlushCharacterAnimation CharacterAnimationList <= 0! self.CurCharacterControlCharacterID=%s", tostring(self.CurCharacterControlCharacterID))
    return
  end
  local CharacterAnimationListWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.CharacterAnimationLisIndex - 1)
  if not CharacterAnimationListWidget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:FlushCharacterAnimation CharacterAnimationListWidget is nil CharacterAnimationLisIndex: %s", tostring(self.CharacterAnimationLisIndex))
    return
  end
  CharacterAnimationListWidget.UniFallView_Item:BP_ResetItems(#self.CharacterAnimationList)
end

function c_UMG_PhotoUI_SidePopup_L:FlushCharacterEmoji()
  local CharacterEmojiListWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.CharacterEmojiListIndex - 1)
  if not CharacterEmojiListWidget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:FlushCharacterAnimation CharacterAnimationListWidget is nil CharacterEmojiListIndex: %s", tostring(self.CharacterEmojiListIndex))
    return
  end
  local CharacterEmojiTitleWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.CharacterEmojiListIndex - 2)
  if not CharacterEmojiTitleWidget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:FlushCharacterAnimation CharacterAnimationListWidget is nil CharacterEmojiTitleWidget: %s", tostring(self.CharacterEmojiListIndex))
    return
  end
  self.CharacterEmojiList = self.PhotoModule:GetCharacterEmojiList(self.CurCharacterControlCharacterID) or {}
  if #self.CharacterEmojiList <= 0 then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:FlushCharacterEmoji CharacterEmojiList <= 0! self.CurCharacterControlCharacterID=%s", tostring(self.CurCharacterControlCharacterID))
    CharacterEmojiListWidget.UniFallView_Item:ClearItems()
    self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 1, false)
    self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 2, false)
    return
  else
    self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 1, true)
    self.WidgetBP.CustomView_List_Content:SetItemIsVisible(self.CharacterEmojiListIndex - 2, true)
  end
  CharacterEmojiListWidget.UniFallView_Item:BP_SetListItems(#self.CharacterEmojiList)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized5(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized5 Widget is nil Index: %s", tostring(Index))
    return
  end
  if not self.CharacterAnimationList[Index] then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized5 self.CharacterAnimationList[Index] is nil Index: %s", tostring(Index))
    return
  end
  local CharacterAnimationID = self.CharacterAnimationList[Index]
  local CharacterControlConfig = self.PhotoModule:GetCharacterControlConfig(CharacterAnimationID)
  if not CharacterControlConfig then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized5 CharacterControlConfig is nil CharacterAnimationID: %s", tostring(CharacterAnimationID))
    return
  end
  if CharacterControlConfig.TabIconPath and CharacterControlConfig.TabIconPath ~= "" then
    self.IconLoader:LoadIcon(CharacterControlConfig.TabIconPath, self, self.SetTextureAsset, Widget.Img_Icon)
  end
  if CharacterControlConfig.TransID then
    Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CharacterControlConfig.TransID))
  end
  Widget.Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.SW_Play:SetVisibility(UE.ESlateVisibility.Collapsed)
  local tempGroupPhotoCharacterInfo = self.PhotoModule:GetGroupPhotoCharacterInfo(self.CurCharacterControlCharacterID)
  if not tempGroupPhotoCharacterInfo then
    return
  end
  if CharacterAnimationID == tempGroupPhotoCharacterInfo.AnimationID then
    Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.TabClickBind4[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind4[Index])
    self.TabClickBind4[Index] = nil
  end
  self.TabClickBind4[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabClick4, Index, CharacterAnimationID)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased5(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind4[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind4[Index])
    self.TabClickBind4[Index] = nil
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabClick4(DelegateID, Index, CharacterAnimationID)
  _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabClick4 CharacterAnimationID: %s self.CurCharacterControlCharacterID", tostring(CharacterAnimationID), tostring(self.CurCharacterControlCharacterID))
  local bPlay = self.PhotoModule:PlayCharacterAnimation(self.CurCharacterControlCharacterID, CharacterAnimationID)
  if not bPlay then
    return
  end
  local CharacterAnimationListWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.CharacterAnimationLisIndex - 1)
  if not CharacterAnimationListWidget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabClick4 CharacterAnimationListWidget is nil CharacterAnimationLisIndex: %s", tostring(self.CharacterAnimationLisIndex))
    return
  end
  for i = 1, #self.CharacterAnimationList do
    local Widget = CharacterAnimationListWidget.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if Widget then
      if i == Index then
        Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized6(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized6 Widget is nil Index: %s", tostring(Index))
    return
  end
  if not self.CharacterEmojiList[Index] then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized6 self.CharacterEmojiList[Index] is nil Index: %s", tostring(Index))
    return
  end
  local CharacterEmojiID = self.CharacterEmojiList[Index]
  local CharacterControlConfig = self.PhotoModule:GetCharacterControlConfig(CharacterEmojiID)
  if not CharacterControlConfig then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized6 CharacterControlConfig is nil CharacterEmojiID: %s", tostring(CharacterEmojiID))
    return
  end
  if CharacterControlConfig.TabIconPath and CharacterControlConfig.TabIconPath ~= "" then
    self.IconLoader:LoadIcon(CharacterControlConfig.TabIconPath, self, self.SetTextureAsset, Widget.Img_Icon)
  end
  if CharacterControlConfig.TransID then
    Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CharacterControlConfig.TransID))
  end
  Widget.Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.SW_Play:SetVisibility(UE.ESlateVisibility.Collapsed)
  local tempGroupPhotoCharacterInfo = self.PhotoModule:GetGroupPhotoCharacterInfo(self.CurCharacterControlCharacterID)
  if not tempGroupPhotoCharacterInfo then
    return
  end
  if CharacterEmojiID == tempGroupPhotoCharacterInfo.EmojiID then
    Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.TabClickBind5[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind5[Index])
    self.TabClickBind5[Index] = nil
  end
  self.TabClickBind5[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabClick5, Index, CharacterEmojiID)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased6(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind5[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind5[Index])
    self.TabClickBind5[Index] = nil
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabClick5(DelegateID, Index, CharacterEmojiID)
  _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabClick5 CharacterEmojiID: %s self.CurCharacterControlCharacterID", tostring(CharacterEmojiID), tostring(self.CurCharacterControlCharacterID))
  self.PhotoModule:PlayCharacterEmoji(self.CurCharacterControlCharacterID, CharacterEmojiID)
  local CharacterEmojiListWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.CharacterEmojiListIndex - 1)
  if not CharacterEmojiListWidget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabClick5 CharacterEmojiListWidget is nil CharacterEmojiListIndex: %s", tostring(self.CharacterEmojiListIndex))
    return
  end
  for i = 1, #self.CharacterEmojiList do
    local Widget = CharacterEmojiListWidget.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if Widget then
      if i == Index then
        Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized7(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized7 Widget is nil Index: %s", tostring(Index))
    return
  end
  local WeatherTabId = Index
  local GameWeatherConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GameWeatherConfig, WeatherTabId)
  if GameWeatherConfigRow and GameWeatherConfigRow.TextID then
    Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(GameWeatherConfigRow.TextID))
  else
    _SP.Logger.LogCfgError("C_GameWeatherConfig", WeatherTabId, nil, "c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized7 GameWeatherRow not found for ID %s", tostring(WeatherTabId))
  end
  if self.TabClickBind6[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind6[Index])
    self.TabClickBind6[Index] = nil
  end
  self.TabClickBind6[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabClick6, Index)
  local IconPath
  for key, value in pairs(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)) do
    if value.PeriodID == self.CacheCurrentGameTimePeriod and value.Weather_Type == WeatherTabId then
      IconPath = value.Icon
      break
    end
  end
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.SetTextureAsset, Widget.Img_Icon)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized7 IconPath is nil WeatherTabId: %s self.CacheCurrentGameTimePeriod: %s", tostring(WeatherTabId), tostring(self.CacheCurrentGameTimePeriod))
  end
  if not _SP.FindValueKeyInTbl(self.WeatherList, self.CacheCurrentGameWeather) and 1 == Index then
    self.CacheCurrentGameWeather = WeatherTabId
  end
  if WeatherTabId == self.CacheCurrentGameWeather then
    Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if _SP.FindValueKeyInTbl(self.WeatherList, WeatherTabId) then
    Widget.Img_Icon:SetRenderOpacity(1)
    Widget.Text_Name:SetRenderOpacity(1)
    Widget.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  else
    Widget.Img_Icon:SetRenderOpacity(0.2)
    Widget.Text_Name:SetRenderOpacity(0.2)
    Widget.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget.Progress:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.SW_Play:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased7(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind6[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind6[Index])
    self.TabClickBind6[Index] = nil
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabClick6(DelegateID, Index)
  local WeatherTabId = Index
  _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:OnTabClick6 WeatherTabId: %s", tostring(WeatherTabId))
  if self.CacheCurrentGameWeather ~= WeatherTabId then
    local WeatherParentWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.WeatherParentIndex - 1)
    if not WeatherParentWidget then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabClick6 - Widget not found by WeatherParentIndex:%s", tostring(self.WeatherParentIndex))
      return
    end
    local NewWeatherWidget = WeatherParentWidget.UniFallView_Item:GetEntryWidgetFromItem(Index - 1)
    if NewWeatherWidget then
      NewWeatherWidget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    local OldWeatherWidget = WeatherParentWidget.UniFallView_Item:GetEntryWidgetFromItem(self.CacheCurrentGameWeather - 1)
    if OldWeatherWidget then
      OldWeatherWidget.UMG_CornerTag_Check:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.CacheCurrentGameWeather = WeatherTabId
  if self.CacheCurrentGameWeather ~= self.CurrentGameWeather then
    self.WidgetBinding.Btn_Discard_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.Btn_Discard:WBPSetDisable(false)
  elseif self.CacheCurrentGameTimePeriod == self.CurrentGameTimePeriod then
    self.WidgetBinding.Btn_Discard_Visibility = UE.ESlateVisibility.HitTestInvisible
    self.WidgetBP.Btn_Discard:WBPSetDisable(true)
  end
end

function c_UMG_PhotoUI_SidePopup_L:RecoverWeatherFocus()
  local WeatherParentWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.WeatherParentIndex - 1)
  if not WeatherParentWidget then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:RecoverWeatherFocus - Widget not found by WeatherParentIndex:%s", tostring(self.WeatherParentIndex))
    return
  end
  local NewWeatherWidget = WeatherParentWidget.UniFallView_Item:GetEntryWidgetFromItem(self.CacheCurrentGameWeather - 1)
  if NewWeatherWidget then
    _SP.UIManager:SwitchFocus(NewWeatherWidget)
  end
end

function c_UMG_PhotoUI_SidePopup_L:GetTimePeriodItemIconByID(ID)
  local C_GameTimeTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GameTimeTable, ID)
  if not C_GameTimeTableRow then
    return nil
  end
  return C_GameTimeTableRow.Icon
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized8(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized8 Widget is nil Index: %s", tostring(Index))
    return
  end
  local IndexN = Index
  local IconPath = self:GetTimePeriodItemIconByID(IndexN)
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.SetTextureAsset, Widget.Img_Time)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryInitialized8 - cannot find Icon info in table:C_GameTimeTable by ID:%s ", tostring(IndexN))
  end
  Widget.image_Selected:SetRenderOpacity(0)
  if self.BindTab_TimeSlotItem[IndexN] then
    for _, v in pairs(self.BindTab_TimeSlotItem[IndexN]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindTab_TimeSlotItem[IndexN] = {}
  self.BindTab_TimeSlotItem[IndexN][1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnClicked, self, self.HandleTimeBtnClick, IndexN)
  self.BindTab_TimeSlotItem[IndexN][2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnHovered, self, self.HandleTimeBtnHover, IndexN, true)
  self.BindTab_TimeSlotItem[IndexN][3] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnUnHovered, self, self.HandleTimeBtnHover, IndexN, false)
  self.BindTab_TimeSlotItem[IndexN][4] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnPressed, self, self.HandleTimeBtnPressed, IndexN, true)
  self.BindTab_TimeSlotItem[IndexN][5] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnReleased, self, self.HandleTimeBtnPressed, IndexN, false)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased8(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTabEntryReleased8 Widget is nil")
    return
  end
  Widget:PlayAnimationReverse(Widget.Select)
  local IndexN = Index + 1
  if self.BindTab_TimeSlotItem[IndexN] then
    for _, v in pairs(self.BindTab_TimeSlotItem[IndexN]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.BindTab_TimeSlotItem[IndexN] = nil
  end
end

function c_UMG_PhotoUI_SidePopup_L:OnTabEntryFinished8()
  self.WidgetBP.List_Time:SetAttachedItemByIndex(self.CurrentGameTimePeriod - 1)
end

function c_UMG_PhotoUI_SidePopup_L:OnTimeSlotItemAttached(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:OnTimeSlotItemAttached Widget is nil")
    return
  end
  Widget:PlayAnimation(Widget.Select)
end

function c_UMG_PhotoUI_SidePopup_L:OnTimeSlotItemAngleChanged(delegateID, Angle, itemWidget)
  if itemWidget then
    UE.USPUIFunctionLibrary.SetRenderTransformAngle(itemWidget.Overlay_Angle, -Angle - 144)
  end
end

function c_UMG_PhotoUI_SidePopup_L:HandleTimeBtnClick(delegateID, IndexN)
  self.CacheCurrentGameTimePeriod = IndexN
  local List_Time = self.WidgetBP.List_Time
  local LastAttachedEleIndex = List_Time:GetAttachedEleIndex()
  if LastAttachedEleIndex ~= IndexN - 1 then
    _SP.Logger.LogFormat("c_UMG_PhotoUI_SidePopup_L:HandleTimeBtnClick IndexN:%s", tostring(IndexN))
    List_Time:SetAttachedItemByIndex(IndexN - 1)
    local OldWidget = List_Time:GetEntryWidgetFromItem(LastAttachedEleIndex)
    if OldWidget then
      OldWidget:PlayAnimationReverse(OldWidget.Select)
    end
    local GameTimePeriodName = self:GetGameTimePeriodName(self.CacheCurrentGameTimePeriod)
    if GameTimePeriodName then
      self.WidgetBP.Text_Time:SetText(_SP.MultiLanguageManager:GetLanguageTransData(GameTimePeriodName))
    end
    local GameTimePeriodStartTime = self:GetGameTimePeriodStartTime(self.CacheCurrentGameTimePeriod)
    if GameTimePeriodStartTime then
      self.WidgetBP.Text_Time_Num:SetText(tostring(GameTimePeriodStartTime))
    end
    local GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
    if not GameBigWorldTime then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:HandleTimeBtnClick - GameBigWorldTime is nil")
      return
    end
    self.WeatherList = GameBigWorldTime:GetPeriodWeather(self.CacheCurrentGameTimePeriod)
    local WeatherParentWidget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(self.WeatherParentIndex - 1)
    if not WeatherParentWidget then
      _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:HandleTimeBtnClick - Widget not found by WeatherParentIndex:%s", tostring(self.WeatherParentIndex))
      return
    end
    WeatherParentWidget.UniFallView_Item:BP_ResetItems(self.C_GameWeatherConfigTableLen)
  end
  if self.CacheCurrentGameTimePeriod ~= self.CurrentGameTimePeriod then
    self.WidgetBinding.Btn_Discard_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.Btn_Discard:WBPSetDisable(false)
  elseif self.CurrentGameWeather == self.CacheCurrentGameWeather then
    self.WidgetBinding.Btn_Discard_Visibility = UE.ESlateVisibility.HitTestInvisible
    self.WidgetBP.Btn_Discard:WBPSetDisable(true)
  end
end

function c_UMG_PhotoUI_SidePopup_L:HandleTimeBtnHover(delegateID, IndexN, IsHovered)
  local List_Time = self.WidgetBP.List_Time
  local BtnWidget = List_Time:GetEntryWidgetFromItem(IndexN - 1)
  if not BtnWidget then
    _SP.Logger.LogWarn("c_UMG_BigWorld_ProactiveTimeManagement:HandleTimeBtnHover - Widget not found by IndexN:%s", tostring(IndexN))
    return
  end
  if IsHovered then
    BtnWidget:PlayAnimation(BtnWidget.Hover)
  else
    BtnWidget:PlayAnimationReverse(BtnWidget.Hover)
  end
end

function c_UMG_PhotoUI_SidePopup_L:HandleTimeBtnPressed(delegateID, IndexN, IsPressed)
  local List_Time = self.WidgetBP.List_Time
  local BtnWidget = List_Time:GetEntryWidgetFromItem(IndexN - 1)
  if not BtnWidget then
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L:HandleTimeBtnPressed - Widget not found by IndexN:%s", tostring(IndexN))
    return
  end
  if IsPressed then
    BtnWidget:PlayAnimation(BtnWidget.Pressed)
  else
    BtnWidget:PlayAnimationReverse(BtnWidget.Pressed)
  end
end

function c_UMG_PhotoUI_SidePopup_L:BindEvent_Btn_Discard_ButtonClickedEvent()
  _SP.Logger.LogWithGFrameNumber("c_UMG_PhotoUI_SidePopup_L_Base:BindEvent_Btn_Discard_ButtonClickedEvent Click")
  if self.CurrentGameWeather ~= self.CacheCurrentGameWeather or self.CurrentGameTimePeriod ~= self.CacheCurrentGameTimePeriod then
    local StartTime = self:GetGameTimePeriodStartTime(self.CacheCurrentGameTimePeriod)
    StartTime = (tonumber(StartTime:match("^(%d+):")) or 0) * 60
    local bSuccess = self.PhotoModule:SetWorldTimeAndWeather(StartTime, self.CacheCurrentGameWeather)
    if not bSuccess then
      local PopupModule = self:GetOtherSubModule("Popup")
      if not PopupModule then
        _SP.Logger.LogError("c_UMG_PhotoUI_SidePopup_L:OnTabClick2 \230\137\190\228\184\141\229\136\176 PopupModule")
        return
      end
      PopupModule:ShowToastWidgetByID(1000012211)
      return
    end
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 14, false, false, false, false, false)
    self.CurrentGameWeather = self.CacheCurrentGameWeather
    self.CurrentGameTimePeriod = self.CacheCurrentGameTimePeriod
    self.WidgetBinding.Btn_Discard_Visibility = UE.ESlateVisibility.HitTestInvisible
    self.WidgetBP.Btn_Discard:WBPSetDisable(true)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_SidePopup_L_Base:BindEvent_Btn_Discard_ButtonClickedEvent CacheValid!")
  end
end

function c_UMG_PhotoUI_SidePopup_L:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_PhotoUI_SidePopup_L:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  _SP.Logger.LogFormat("[PhotoUI]c_UMG_PhotoUI_SidePopup_L:OnKeyHappened_UIManager bIsTrigger:%s InputLogicKey:%s MoveVec.X:%s MoveVec.Y:%s", bIsTrigger, UIInputEvent.InputLogicKey, UIInputEvent.AxisValue.X, UIInputEvent.AxisValue.Y)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      self.bExitFromKey = true
      self:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
      if self.IsMoveMode then
        return false
      else
        return true
      end
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self.PhotoModule and self.PhotoModule:IsControllerMoveArmed() then
      self.bGamepadMoveCharacter = self.PhotoModule:UpdateControllerMoveCharacter(UIInputEvent.AxisValue, not self.bGamepadMove)
      self.bGamepadMove = true
      return true
    elseif self.IsMoveMode then
      if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up then
        self.PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.TopVector)
        return true
      elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down then
        self.PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.BottomVector)
        return true
      elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Left then
        self.PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.LeftVector)
        return true
      elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Right then
        self.PhotoModule:OnCameraMoved(self.ParentSubModule.SubModuleConfig.RightVector)
        return true
      end
    end
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move and self.PhotoModule then
    self.PhotoModule:EndControllerMoveCharacter()
    self.bGamepadMove = false
  end
  return false
end

function c_UMG_PhotoUI_SidePopup_L:OnPhotoSettingChanged(settingID, value, bEnable)
  if not self.SettingIDToIndex then
    return
  end
  local index = self.SettingIDToIndex[settingID]
  if not index then
    return
  end
  index = index - 1
  self.WidgetBP.CustomView_List_Content:SetItemIsVisible(index, bEnable)
  if bEnable then
    local Widget = self.WidgetBP.CustomView_List_Content:GetEntryWidgetFromItem(index)
    self:OnTabEntryInitialized2(-1, index, Widget)
  end
end

function c_UMG_PhotoUI_SidePopup_L:_TrackHideSettingToggle(settingId, bOn)
  local SMC = self.ParentSubModule.SubModuleConfig
  local TrackButtonName = SMC.TrackHideSettingMap[settingId]
  if not TrackButtonName then
    return
  end
  local config = _SP.TrackSystem.Config
  local MainEventData = self.ParentSubModule:TrackGetCommonData()
  MainEventData.button_name = tostring(TrackButtonName)
  MainEventData.type = tostring(bOn and SMC.ETrackType.On or SMC.ETrackType.Off)
  self.ParentSubModule:AppendSourceContext(MainEventData)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Photo, config.SubCategoryType.Photo_Main, MainEventData)
  local ModelSetEventData = self.ParentSubModule:TrackGetCommonData()
  ModelSetEventData.type = tostring(TrackButtonName)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Photo, config.SubCategoryType.Photo_Model_Set, ModelSetEventData)
end

function c_UMG_PhotoUI_SidePopup_L:_TrackPhotoModelSetDone()
  local event_data = self.ParentSubModule:TrackGetCommonData()
  event_data.setting_info = self.ParentSubModule:BuildPhotoModelSettingInfo()
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Photo, config.SubCategoryType.Photo_Model_Set, event_data)
end

function c_UMG_PhotoUI_SidePopup_L:ProcessCharacterControlMoveMode()
  _SP.Logger.Log("c_UMG_PhotoUI_SidePopup_L:ProcessCharacterControlMoveMode IsMoveMode=%s self.TabID=%s", tostring(self.IsMoveMode), tostring(self.TabID))
  if self.TabID ~= _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CharacterControl then
    return
  end
  if self.IsMoveMode then
    self.WidgetBP.HorizontalBox_52:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Panel_Content:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Overlay_List:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CanvasPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Img_Bg_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 12, true)
    local groupPhotoCharacterNum = _SP.SPUtil.CountTableNum(self.PhotoModule:GetGroupPhotoCharacterInfo()) or 0
    self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item:LockListNavigation(0, groupPhotoCharacterNum)
    if self.PhotoModule:GetSelectPhotoCharacter() == nil then
      self.PhotoModule:SetSelectPhotoCharacter(self.CurCharacterControlCharacterID, true)
    else
      self.PhotoModule:SetControllerMoveArmed(true)
    end
  else
    self.WidgetBP.HorizontalBox_52:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_Content:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Overlay_List:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.CanvasPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Img_Bg_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_PhotoUI_SidePopup_Avatar_List.UniFallView_Item:UnlockListNavigation()
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 11, true)
    _SP.UIManager:SwitchFocus(self.WidgetBP.UniFallView_List)
    self.PhotoModule:SetControllerMoveArmed(false)
  end
  self:RefreshPhotoUIState()
end

return c_UMG_PhotoUI_SidePopup_L
