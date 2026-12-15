local c_UMG_CoffeeMake_Round_Select_1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ENTRY_TYPE_TITLE = 0
local ENTRY_TYPE_ITEM = 1
local CUPSIZE_ITEM_NUM = 3

function c_UMG_CoffeeMake_Round_Select_1:OnConstruct()
  self.GeneratedVMBindInfo_ReadOnly = {
    Ingredient_Main_Btn_Next_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ingredient_Main_Btn_Next_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_CoffeeMake_Round_Select_1:OnInitialize()
  self.StepUISystem = self:GetSubModuleSystem("StepUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.SelectedIngreID = 0
  self.SelectedCupSizeIndex = 0
  self.bConfirmPending = false
  self.CoffeeIngreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CoffeeIngre)
  self.CoffeeIngreIndexMap = {}
  for ID, _ in pairs(self.CoffeeIngreTable or {}) do
    self.CoffeeIngreIndexMap[#self.CoffeeIngreIndexMap + 1] = ID
  end
  self.CVInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Ingredient_Main.CustomView_ingredient.BP_OnEntryInitialized, self, self._OnCVEntryInitialized)
  self.CVReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Ingredient_Main.CustomView_ingredient.BP_OnEntryReleased, self, self._OnCVEntryReleased)
  self.ItemClickBinds = {}
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CoffeeMake_Round_Select_1:OnUnInitialize()
  if self.CVInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CVInitHandle)
    self.CVInitHandle = nil
  end
  if self.CVReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CVReleasedHandle)
    self.CVReleasedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:_ClearAllItemClickBinds()
  self.CoffeeIngreTable = nil
  self.CoffeeIngreIndexMap = nil
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_CoffeeMake_Round_Select_1:OnShow()
  self.SelectedIngreID = 0
  self.SelectedCupSizeIndex = 0
  self.bConfirmPending = false
  self:_SetStaticContent()
  self:_BuildIngreUnlockList()
  self:_ClearAllItemClickBinds()
  local EntryList = {ENTRY_TYPE_TITLE}
  for _ = 1, #self.CoffeeIngreIndexMap do
    EntryList[#EntryList + 1] = ENTRY_TYPE_ITEM
  end
  EntryList[#EntryList + 1] = ENTRY_TYPE_TITLE
  for _ = 1, CUPSIZE_ITEM_NUM do
    EntryList[#EntryList + 1] = ENTRY_TYPE_ITEM
  end
  self.WidgetBP.Ingredient_Main.CustomView_ingredient:SetEntryList(EntryList)
  self:_UpdateConfirmButtonState()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetQuickKeyEnable(true)
end

function c_UMG_CoffeeMake_Round_Select_1:OnHidden()
  self:_ClearAllItemClickBinds()
  self:SetQuickKeyEnable(false)
end

function c_UMG_CoffeeMake_Round_Select_1:_OnCVEntryInitialized(DelegateID, i, Widget)
  if not Widget then
    return
  end
  local ItemIndex = i + 1
  local EntryClassIndex = self.WidgetBP.Ingredient_Main.CustomView_ingredient:GetEntryClassIndex(i)
  if EntryClassIndex == ENTRY_TYPE_TITLE then
    local CoffeeNum = #self.CoffeeIngreIndexMap
    if 1 == ItemIndex then
      Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1890210140))
    elseif ItemIndex == 2 + CoffeeNum then
      Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1890210271))
    end
  elseif EntryClassIndex == ENTRY_TYPE_ITEM then
    local CoffeeNum = #self.CoffeeIngreIndexMap
    if ItemIndex >= 2 and ItemIndex <= 1 + CoffeeNum then
      local IngreIndex = ItemIndex - 1
      local ClickHandle = _SP.UIUtil.BindButtonClickWithTolerance(Widget.Btn_Click, self, self._OnIngreItemClicked, nil, self.WidgetBP.Ingredient_Main.CustomView_ingredient, ItemIndex, IngreIndex)
      self.ItemClickBinds[ItemIndex] = ClickHandle
      Widget.Switcher_CheckBox:SetActiveWidgetIndex(1)
      self:_SetIngreItemData(Widget, IngreIndex)
      self:_SetIngreItemSelected(Widget, false)
    elseif ItemIndex >= 3 + CoffeeNum then
      local CupSizeIndex = ItemIndex - (2 + CoffeeNum)
      local ClickHandle = _SP.UIUtil.BindButtonClickWithTolerance(Widget.Btn_Click, self, self._OnCupSizeItemClicked, nil, self.WidgetBP.Ingredient_Main.CustomView_ingredient, ItemIndex, CupSizeIndex)
      self.ItemClickBinds[ItemIndex] = ClickHandle
      Widget.Switcher_CheckBox:SetActiveWidgetIndex(1)
      if Widget.Panel_Lock then
        Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      local TextField = "CupSize_" .. CupSizeIndex .. "_TextID"
      local TextID = self.StepUISystem.SubModuleConfig[TextField]
      if TextID then
        Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
      end
      local IconField = "CupSize_" .. CupSizeIndex .. "_IconPath"
      local IconPath = self.StepUISystem.SubModuleConfig[IconField]
      if IconPath and "" ~= IconPath then
        self.IconLoader:LoadIcon(IconPath, self, self._OnCupSizeItemIconLoaded, ItemIndex, CupSizeIndex)
      end
      self:_SetIngreItemSelected(Widget, false)
    end
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_OnCVEntryReleased(DelegateID, i, Widget)
  local ItemIndex = i + 1
  if self.ItemClickBinds[ItemIndex] then
    _SP.UIUtil.UnbindButtonClickWithTolerance(self.ItemClickBinds[ItemIndex])
    self.ItemClickBinds[ItemIndex] = nil
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_OnIngreItemClicked(DelegateID, ItemIndex, IngreIndex)
  local IngreID = self.CoffeeIngreIndexMap[IngreIndex]
  local IngreData = self.CoffeeIngreTable and self.CoffeeIngreTable[IngreID]
  if not IngreData then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_1:_OnIngreItemClicked IngreData is nil")
    return
  end
  if not self.UnlockIngreIDList[IngreID] then
    _SP.Logger.LogFormat("c_UMG_CoffeeMake_Round_Select_1:_OnIngreItemClicked IngreID=%d is locked", IngreID)
    return
  end
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Round_Select_1:_OnIngreItemClicked IngreID=%d, IngreIndex=%d", IngreID, IngreIndex)
  if self.SelectedIngreID == IngreID then
    local LastWidget = self:_GetIngreItemWidget(ItemIndex)
    if LastWidget then
      self:_SetIngreItemSelected(LastWidget, false)
    end
    self.SelectedIngreID = 0
    self:_UpdateConfirmButtonState()
    self:_NotifyMainProList()
  else
    if self.SelectedIngreID > 0 then
      local LastIngreIndex = 0
      for i, ID in ipairs(self.CoffeeIngreIndexMap) do
        if ID == self.SelectedIngreID then
          LastIngreIndex = i
          break
        end
      end
      if LastIngreIndex > 0 then
        local LastWidget = self:_GetIngreItemWidget(LastIngreIndex + 1)
        if LastWidget then
          self:_SetIngreItemSelected(LastWidget, false)
        end
      end
    end
    self.SelectedIngreID = IngreID
    local CurrWidget = self:_GetIngreItemWidget(ItemIndex)
    if CurrWidget then
      self:_SetIngreItemSelected(CurrWidget, true)
    end
    self:_UpdateConfirmButtonState()
    self:_NotifyMainProList()
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_OnCupSizeItemClicked(DelegateID, ItemIndex, CupSizeIndex)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Round_Select_1:_OnCupSizeItemClicked CupSizeIndex=%d", CupSizeIndex)
  if self.SelectedCupSizeIndex == CupSizeIndex then
    local LastWidget = self:_GetCupSizeItemWidget(self:_GetCupSizeItemIndex(CupSizeIndex))
    if LastWidget then
      self:_SetIngreItemSelected(LastWidget, false)
    end
    self.SelectedCupSizeIndex = 0
  else
    if self.SelectedCupSizeIndex > 0 then
      local LastCupItemIndex = self:_GetCupSizeItemIndex(self.SelectedCupSizeIndex)
      local LastWidget = self:_GetCupSizeItemWidget(LastCupItemIndex)
      if LastWidget then
        self:_SetIngreItemSelected(LastWidget, false)
      end
    end
    self.SelectedCupSizeIndex = CupSizeIndex
    local CurrWidget = self:_GetCupSizeItemWidget(ItemIndex)
    if CurrWidget then
      self:_SetIngreItemSelected(CurrWidget, true)
    end
  end
  self:_UpdateConfirmButtonState()
end

function c_UMG_CoffeeMake_Round_Select_1:_GetCupSizeItemIndex(CupSizeIndex)
  local CoffeeNum = #self.CoffeeIngreIndexMap
  return 2 + CoffeeNum + CupSizeIndex
end

function c_UMG_CoffeeMake_Round_Select_1:_GetIngreItemWidget(ItemIndex)
  local CV = self.WidgetBP.Ingredient_Main.CustomView_ingredient
  if not CV then
    return nil
  end
  return CV:GetEntryWidgetFromItem(ItemIndex - 1)
end

function c_UMG_CoffeeMake_Round_Select_1:_GetCupSizeItemWidget(ItemIndex)
  local CV = self.WidgetBP.Ingredient_Main.CustomView_ingredient
  if not CV then
    return nil
  end
  return CV:GetEntryWidgetFromItem(ItemIndex - 1)
end

function c_UMG_CoffeeMake_Round_Select_1:_SetIngreItemSelected(Widget, Selected)
  if Widget and Widget.CheckBox_Single then
    Widget.CheckBox_Single:WBPSetActive(Selected)
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_SetIngreItemData(InnerWidget, IngreIndex)
  local IngreID = self.CoffeeIngreIndexMap[IngreIndex]
  local IngreData = self.CoffeeIngreTable and self.CoffeeIngreTable[IngreID]
  if not IngreData then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_1:_SetIngreItemData IngreData is nil")
    return
  end
  InnerWidget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(IngreData.Name))
  if InnerWidget.Img_icon and IngreData.IconPath and IngreData.IconPath ~= "" then
    local ItemIndex = IngreIndex + 1
    self.IconLoader:LoadIcon(IngreData.IconPath, self, self._OnIngreItemIconLoaded, ItemIndex)
  end
  if InnerWidget.Panel_Lock then
    InnerWidget.Panel_Lock:SetVisibility(self.UnlockIngreIDList[IngreID] and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_OnIngreItemIconLoaded(Texture, ItemIndex)
  local Widget = self:_GetIngreItemWidget(ItemIndex)
  if Widget and Widget.Img_icon then
    Widget.Img_icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_OnCupSizeItemIconLoaded(Texture, ItemIndex, CupSizeIndex)
  local Widget = self:_GetCupSizeItemWidget(ItemIndex)
  if Widget and Widget.Img_icon then
    Widget.Img_icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_ClearAllItemClickBinds()
  for _, Handle in pairs(self.ItemClickBinds or {}) do
    if Handle then
      _SP.UIUtil.UnbindButtonClickWithTolerance(Handle)
    end
  end
  self.ItemClickBinds = {}
end

function c_UMG_CoffeeMake_Round_Select_1:_UpdateConfirmButtonState()
  if self.WidgetBP.Ingredient_Main.Btn_Next then
    if 0 ~= self.SelectedIngreID then
      self.WidgetBP.Ingredient_Main.Btn_Next:WBPSetDisable(false)
    else
      self.WidgetBP.Ingredient_Main.Btn_Next:WBPSetDisable(true)
    end
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_SetStaticContent()
  self:SetWidgetLuaBindingLocalizedText("Ingredient_Main_Btn_Next_Text_Info_Text", 1890210172)
end

function c_UMG_CoffeeMake_Round_Select_1:BindEvent_Ingredient_Main_Btn_Next_ButtonClickedEvent()
  if 0 == self.SelectedIngreID then
    _SP.Logger.Log("c_UMG_CoffeeMake_Round_Select_1:BindEvent_Ingredient_Main_Btn_Next_ButtonClickedEvent no coffee bean selected")
    return
  end
  if self.bConfirmPending then
    return
  end
  self:_NotifyResultToMain()
  self.bConfirmPending = true
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Round_Select_1:BindEvent_Ingredient_Main_Btn_Next_ButtonClickedEvent SelectedIngreID=%d, SelectedCupSizeIndex=%d", self.SelectedIngreID, self.SelectedCupSizeIndex)
  local Delegate = self.StepUISystem:GetStepDelegate()
  if Delegate then
    Delegate:ExecuteIfBind(self.SelectedIngreID, self.SelectedCupSizeIndex)
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_BuildIngreUnlockList()
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if not CoffeeMakeModule then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_1:_BuildIngreUnlockList CoffeeMakeModule is nil")
    return {}
  end
  self.UnlockIngreIDList = {}
  local UnlockList = CoffeeMakeModule:GetUnlockIngreIDList()
  for _, UnlockID in pairs(UnlockList) do
    self.UnlockIngreIDList[UnlockID] = true
  end
end

function c_UMG_CoffeeMake_Round_Select_1:_NotifyMainProList()
  local MainCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if not MainCtrl then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_1:_NotifyMainProList MainCtrl is nil")
    return
  end
  local IconPath, bHasIcon
  if self.SelectedIngreID and self.SelectedIngreID > 0 then
    local IngreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeIngre, self.SelectedIngreID)
    if IngreData and IngreData.IconPath and IngreData.IconPath ~= "" then
      IconPath = IngreData.IconPath
      bHasIcon = true
    end
  end
  MainCtrl:_NotifyStepUISelectedIcon(self.StepUISystem.StepType, IconPath, true == bHasIcon)
end

function c_UMG_CoffeeMake_Round_Select_1:OnInputDeviceChanged(DeviceType)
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

function c_UMG_CoffeeMake_Round_Select_1:_NotifyResultToMain()
  local MainCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if MainCtrl and MainCtrl.PlayAnimThenLateRefreshProList then
    MainCtrl:PlayAnimThenLateRefreshProList(self.StepUISystem.StepType)
  end
end

function c_UMG_CoffeeMake_Round_Select_1:SetStepWidgetShow(bShow)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Round_Select_1:SetStepWidgetShow bShow=%s", tostring(bShow))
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

function c_UMG_CoffeeMake_Round_Select_1:SetQuickKeyEnable(Enable)
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if not InputSystem then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Round_Select_1:SetQuickKeyEnable InputSystem not valid")
    return
  end
  if Enable and not self.QuickKeyHandle then
    self.QuickKeyHandle = InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space, UE.ESPInputTriggerType.Pressed, self, self.OnQuickKeyInputClick)
  elseif not Enable and self.QuickKeyHandle then
    InputSystem:UnBindLogicKeyEvent(self.QuickKeyHandle)
    self.QuickKeyHandle = nil
  end
end

function c_UMG_CoffeeMake_Round_Select_1:OnQuickKeyInputClick()
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.KeyboardAndMouse then
    _SP.Logger.Log("c_UMG_CoffeeMake_Round_Select_1:OnQuickKeyInputClick")
    self:BindEvent_Ingredient_Main_Btn_Next_ButtonClickedEvent()
  end
end

return c_UMG_CoffeeMake_Round_Select_1
