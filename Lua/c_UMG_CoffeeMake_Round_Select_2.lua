local c_UMG_CoffeeMake_Round_Select_2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ENTRY_TYPE_TITLE = 0
local ENTRY_TYPE_ITEM = 1

function c_UMG_CoffeeMake_Round_Select_2:OnConstruct()
  self.GeneratedVMBindInfo_ReadOnly = {
    Ingredient_Main_Btn_Next_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ingredient_Main_Btn_Next_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_CoffeeMake_Round_Select_2:OnInitialize()
  self.StepUISystem = self:GetSubModuleSystem("StepUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.SelectedInsIDsByGroup = {}
  self.AddInsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns)
  self.AddInsGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CoffeeAddInsGroup)
  self.GroupList = {}
  self.GroupEntryRange = {}
  self.CVInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Ingredient_Main.CustomView_ingredient.BP_OnEntryInitialized, self, self._OnCVEntryInitialized)
  self.CVReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Ingredient_Main.CustomView_ingredient.BP_OnEntryReleased, self, self._OnCVEntryReleased)
  self.ItemClickBinds = {}
  self.LastFoamState = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_CoffeeMake_Round_Select_2:OnUnInitialize()
  if self.CVInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CVInitHandle)
    self.CVInitHandle = nil
  end
  if self.CVReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CVReleasedHandle)
    self.CVReleasedHandle = nil
  end
  self:_ClearAllItemClickBinds()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.GroupList = nil
  self.SelectedInsIDsByGroup = nil
  self.GroupEntryRange = nil
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_CoffeeMake_Round_Select_2:OnShow()
  self._NextBtnClicked = false
  self:_InitGroupList()
  self:_BuildAddInsUnlockList()
  self:_ClearAllItemClickBinds()
  local EntryList = {}
  self.GroupEntryRange = {}
  for GroupIndex = 1, #self.GroupList do
    local Group = self.GroupList[GroupIndex]
    if Group then
      EntryList[#EntryList + 1] = ENTRY_TYPE_TITLE
      local FirstItemIndex = #EntryList + 1
      for _ = 1, #Group.InsList do
        EntryList[#EntryList + 1] = ENTRY_TYPE_ITEM
      end
      self.GroupEntryRange[GroupIndex] = {
        StartIndex = FirstItemIndex,
        EndIndex = #EntryList
      }
    end
  end
  self.WidgetBP.Ingredient_Main.CustomView_ingredient:SetEntryList(EntryList)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:_SetStaticContent()
  self:SetQuickKeyEnable(true)
end

function c_UMG_CoffeeMake_Round_Select_2:OnHidden()
  self:_ClearAllItemClickBinds()
  self:SetQuickKeyEnable(false)
end

function c_UMG_CoffeeMake_Round_Select_2:_InitGroupList()
  self.GroupList = {}
  if not self.AddInsTable or not self.AddInsGroupTable then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_2:_InitGroupList tables are nil")
    return
  end
  for _, GroupData in pairs(self.AddInsGroupTable) do
    self.GroupList[#self.GroupList + 1] = {
      ID = GroupData.ID,
      Name = GroupData.Name,
      bSingle = GroupData.bSingle,
      InsList = {}
    }
  end
  for _, Ins in pairs(self.AddInsTable) do
    local GroupID = Ins.GroupID
    local Group
    for i = 1, #self.GroupList do
      if self.GroupList[i].ID == GroupID then
        Group = self.GroupList[i]
        break
      end
    end
    if Group then
      Group.InsList[#Group.InsList + 1] = Ins
    end
  end
  self.SelectedInsIDsByGroup = {}
end

function c_UMG_CoffeeMake_Round_Select_2:_LookupItemByGlobalIndex(ItemIndex)
  for GroupIndex, Range in pairs(self.GroupEntryRange or {}) do
    if ItemIndex >= Range.StartIndex and ItemIndex <= Range.EndIndex then
      return GroupIndex, ItemIndex - Range.StartIndex + 1
    end
  end
  return nil, nil
end

function c_UMG_CoffeeMake_Round_Select_2:_OnCVEntryInitialized(DelegateID, i, Widget)
  if not Widget then
    return
  end
  local ItemIndex = i + 1
  local EntryClassIndex = self.WidgetBP.Ingredient_Main.CustomView_ingredient:GetEntryClassIndex(i)
  if EntryClassIndex == ENTRY_TYPE_TITLE then
    local PrevEnd = 0
    for GroupIndex = 1, #self.GroupList do
      local TitleIndex = PrevEnd + 1
      if ItemIndex == TitleIndex then
        local Group = self.GroupList[GroupIndex]
        if Group then
          Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Group.Name))
        end
        break
      end
      local Range = self.GroupEntryRange[GroupIndex]
      if Range then
        PrevEnd = Range.EndIndex
      end
    end
  elseif EntryClassIndex == ENTRY_TYPE_ITEM then
    local GroupIndex, InsIndex = self:_LookupItemByGlobalIndex(ItemIndex)
    if not GroupIndex or not InsIndex then
      return
    end
    local Group = self.GroupList[GroupIndex]
    if not Group then
      return
    end
    local Ins = Group.InsList[InsIndex]
    if not Ins then
      return
    end
    if not self.SelectedInsIDsByGroup[GroupIndex] then
      self.SelectedInsIDsByGroup[GroupIndex] = {}
    end
    Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Ins.Name))
    Widget.Switcher_CheckBox:SetActiveWidgetIndex(Group.bSingle and 1 or 0)
    if Widget.Panel_Lock then
      Widget.Panel_Lock:SetVisibility(self.UnlockAddInsIDList[Ins.ID] and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.IconLoader and Widget.Img_icon and Ins.IconPath and Ins.IconPath ~= "" then
      self.IconLoader:LoadIcon(Ins.IconPath, self, self._OnInsItemIconLoaded, GroupIndex, InsIndex, ItemIndex)
    end
    local bSelected = self.SelectedInsIDsByGroup[GroupIndex][Ins.ID] == true
    if Group.bSingle then
      Widget.CheckBox_Single:WBPSetActive(bSelected)
    else
      Widget.CheckBox:WBPSetActive(bSelected)
    end
    local ClickHandle = _SP.UIUtil.BindButtonClickWithTolerance(Widget.Btn_Click, self, self._OnInsItemClicked, nil, self.WidgetBP.Ingredient_Main.CustomView_ingredient, GroupIndex, InsIndex, Ins.ID, ItemIndex)
    self.ItemClickBinds[ItemIndex] = ClickHandle
  end
end

function c_UMG_CoffeeMake_Round_Select_2:_OnCVEntryReleased(DelegateID, i, Widget)
  local ItemIndex = i + 1
  if self.ItemClickBinds[ItemIndex] then
    _SP.UIUtil.UnbindButtonClickWithTolerance(self.ItemClickBinds[ItemIndex])
    self.ItemClickBinds[ItemIndex] = nil
  end
end

function c_UMG_CoffeeMake_Round_Select_2:_RefreshAllInsItemSelection(GroupIndex, Group)
  if not self.SelectedInsIDsByGroup[GroupIndex] then
    self.SelectedInsIDsByGroup[GroupIndex] = {}
  end
  local Range = self.GroupEntryRange[GroupIndex]
  if not Range then
    return
  end
  for i = 1, #Group.InsList do
    local ItemIndex = Range.StartIndex + i - 1
    local itemWidget = self:_GetInsItemWidget(ItemIndex)
    if not itemWidget then
      _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_2:_RefreshAllInsItemSelection itemWidget is nil, GroupIndex: %d, InsIndex: %d", GroupIndex, i)
    else
      local id = Group.InsList[i].ID
      local bSelected = self.SelectedInsIDsByGroup[GroupIndex][id] == true
      if Group.bSingle then
        itemWidget.CheckBox_Single:WBPSetActive(bSelected)
      else
        itemWidget.CheckBox:WBPSetActive(bSelected)
      end
    end
  end
end

function c_UMG_CoffeeMake_Round_Select_2:_OnInsItemClicked(DelegateID, GroupIndex, InsIndex, InsID, ItemIndex)
  if not self.GroupList then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_2:_OnInsItemClicked self.GroupList is nil")
    return
  end
  if not self.UnlockAddInsIDList[InsID] then
    _SP.Logger.LogFormat("c_UMG_CoffeeMake_Round_Select_2:_OnInsItemClicked InsID=%d is locked", InsID)
    return
  end
  local Group = self.GroupList[GroupIndex]
  if not Group then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_2:_OnInsItemClicked Group not found, GroupIndex: %d", GroupIndex)
    return
  end
  if not self.SelectedInsIDsByGroup[GroupIndex] then
    self.SelectedInsIDsByGroup[GroupIndex] = {}
  end
  if Group.bSingle then
    local bSelected = self.SelectedInsIDsByGroup[GroupIndex][InsID] == true
    self.SelectedInsIDsByGroup[GroupIndex] = {}
    if not bSelected then
      self.SelectedInsIDsByGroup[GroupIndex][InsID] = true
    end
  else
    local bSelected = self.SelectedInsIDsByGroup[GroupIndex][InsID] == true
    self.SelectedInsIDsByGroup[GroupIndex][InsID] = not bSelected
  end
  self:_RefreshAllInsItemSelection(GroupIndex, Group)
  self:_NotifyMainProList()
end

function c_UMG_CoffeeMake_Round_Select_2:_GetInsItemWidget(ItemIndex)
  local CV = self.WidgetBP.Ingredient_Main.CustomView_ingredient
  if not CV then
    return nil
  end
  return CV:GetEntryWidgetFromItem(ItemIndex - 1)
end

function c_UMG_CoffeeMake_Round_Select_2:_OnInsItemIconLoaded(Texture, GroupIndex, InsIndex, ItemIndex)
  local InnerWidget = self:_GetInsItemWidget(ItemIndex)
  if InnerWidget and InnerWidget.Img_icon then
    InnerWidget.Img_icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CoffeeMake_Round_Select_2:_ClearAllItemClickBinds()
  for _, Handle in pairs(self.ItemClickBinds or {}) do
    if Handle then
      _SP.UIUtil.UnbindButtonClickWithTolerance(Handle)
    end
  end
  self.ItemClickBinds = {}
end

function c_UMG_CoffeeMake_Round_Select_2:_SetStaticContent()
  self:SetWidgetLuaBindingLocalizedText("Ingredient_Main_Btn_Next_Text_Info_Text", 1890210172)
end

function c_UMG_CoffeeMake_Round_Select_2:BindEvent_Ingredient_Main_Btn_Next_ButtonClickedEvent()
  if self._NextBtnClicked then
    return
  end
  self._NextBtnClicked = true
  self:_NotifyResultToMain()
  local AddInsIDList = {}
  for _, idMap in pairs(self.SelectedInsIDsByGroup) do
    for id, v in pairs(idMap) do
      if v then
        AddInsIDList[#AddInsIDList + 1] = id
      end
    end
  end
  local Delegate = self.StepUISystem:GetStepDelegate()
  if Delegate then
    Delegate:ExecuteIfBind(AddInsIDList)
  end
end

function c_UMG_CoffeeMake_Round_Select_2:_BuildAddInsUnlockList()
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if not CoffeeMakeModule then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_1:_BuildIngreUnlockList CoffeeMakeModule is nil")
    return {}
  end
  self.UnlockAddInsIDList = {}
  local UnlockList = CoffeeMakeModule:GetUnlockAddInsIDList()
  for _, UnlockID in pairs(UnlockList) do
    self.UnlockAddInsIDList[UnlockID] = true
  end
end

function c_UMG_CoffeeMake_Round_Select_2:_NotifyMainProList()
  local MainCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if not MainCtrl then
    return
  end
  local CurrentFoamState = false
  for _, idMap in pairs(self.SelectedInsIDsByGroup or {}) do
    for AddInsID, selected in pairs(idMap) do
      if selected then
        local InsData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns, AddInsID)
        if InsData and InsData.bNeedFoam == true then
          CurrentFoamState = true
          break
        end
      end
    end
    if CurrentFoamState then
      break
    end
  end
  local IconPath, bHasIcon
  for _, idMap in pairs(self.SelectedInsIDsByGroup or {}) do
    for AddInsID, selected in pairs(idMap) do
      if selected then
        local InsData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns, AddInsID)
        if InsData and InsData.IconPath and InsData.IconPath ~= "" then
          IconPath = InsData.IconPath
          bHasIcon = true
          break
        end
      end
    end
    if bHasIcon then
      break
    end
  end
  if CurrentFoamState ~= self.LastFoamState then
    self.LastFoamState = CurrentFoamState
    MainCtrl:_RefreshProList()
  else
    MainCtrl:_NotifyStepUISelectedIcon(self.StepUISystem.StepType, IconPath, true == bHasIcon)
  end
end

function c_UMG_CoffeeMake_Round_Select_2:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.KeyboardAndMouse then
    self:SetWidgetLuaBindingValue("Ingredient_Main_Btn_Next_Key_Console_Txt_Key_Text", "<img id=\"SpaceBar\"/>")
    self.WidgetBP.Ingredient_Main.Btn_Next:WBPSetInputPrompt(true)
  elseif DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("Ingredient_Main_Btn_Next_Key_Console_Txt_Key_Text", "<img id=\"Gamepad_FaceButton_Top\"/>")
    self.WidgetBP.Ingredient_Main.Btn_Next:WBPSetInputPrompt(true)
  else
    self.WidgetBP.Ingredient_Main.Btn_Next:WBPSetInputPrompt(false)
  end
end

function c_UMG_CoffeeMake_Round_Select_2:_NotifyResultToMain()
  local MainCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if MainCtrl and MainCtrl.PlayAnimThenLateRefreshProList then
    MainCtrl:PlayAnimThenLateRefreshProList(self.StepUISystem.StepType)
  end
end

function c_UMG_CoffeeMake_Round_Select_2:SetStepWidgetShow(bShow)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Round_Select_2:SetStepWidgetShow bShow=%s", tostring(bShow))
  if bShow then
    if self.bIsNotShow then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
      self.bIsNotShow = nil
    end
  else
    if not self.bIsNotShow then
      self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Switch_In)
    end
    self.bIsNotShow = true
  end
end

function c_UMG_CoffeeMake_Round_Select_2:SetQuickKeyEnable(Enable)
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if not InputSystem then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_2:SetQuickKeyEnable InputSystem not valid")
    return
  end
  if Enable and not self.QuickKeyHandle then
    self.QuickKeyHandle = InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space, UE.ESPInputTriggerType.Pressed, self, self.OnQuickKeyInputClick)
  elseif not Enable and self.QuickKeyHandle then
    InputSystem:UnBindLogicKeyEvent(self.QuickKeyHandle)
    self.QuickKeyHandle = nil
  end
end

function c_UMG_CoffeeMake_Round_Select_2:OnQuickKeyInputClick()
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.KeyboardAndMouse then
    _SP.Logger.Log("c_UMG_CoffeeMake_Round_Select_2:OnQuickKeyInputClick")
    self:BindEvent_Ingredient_Main_Btn_Next_ButtonClickedEvent()
  end
end

return c_UMG_CoffeeMake_Round_Select_2
