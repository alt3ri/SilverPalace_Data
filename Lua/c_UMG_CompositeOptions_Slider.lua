local c_UMG_CompositeOptions_Slider = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MaxDaleyTime = 5

function c_UMG_CompositeOptions_Slider:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Compose_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Compose_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Function_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Text_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Text_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_SynthesizedType_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RichTxtComposesizedCost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_LimitCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_ComposeNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VB_CompositeNumSelected_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Compose_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Compose_Icon_Currency_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Compose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Compose_NoMoney_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Compose_NoMoney_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Compose_NoMoney_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.ItemComposeSystem = self:GetSubModuleSystem("ItemCompose")
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_CompositeOptions_Slider")
  self.MaterialChoiceDisplayObject = self.ViewModel:GetWidgetLuaObject("UMG_MaterialChoiceDisplay")
  if not self.MaterialChoiceDisplayObject then
    _SP.Logger.LogError("c_UMG_CompositeOptions_Slider:OnInitialize MaterialChoiceDisplayObject is nil")
    return
  end
  self.SliderObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_ChangeQuantity)
  if not self.SliderObject then
    _SP.Logger.LogError("c_UMG_CompositeOptions_Slider:OnInitialize SliderObject is nil")
    return
  end
end

function c_UMG_CompositeOptions_Slider:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_CompositeOptions_Slider:OnShow()
  self.SliderObject:BindChangeValueEvent(self, self.OnChangeValueEvent)
  self.IsCanClick = true
  self:RegisterComposeEndDelegate()
end

function c_UMG_CompositeOptions_Slider:OnHidden()
  self.SliderObject:UnBindChangeValueEvent()
  self:UnRegisterComposeEndDelegate()
end

function c_UMG_CompositeOptions_Slider:OnChangeValueEvent(Value)
  self.SynthesisCount = Value
  self:ResetDisplayRestrictions()
end

function c_UMG_CompositeOptions_Slider:BindEvent_Btn_Function_ButtonClickedEvent()
  if 0 == self.WidgetBinding.Switcher_SynthesizedType_ActiveWidgetIndex then
    _SP.Logger.LogWarn("c_UMG_ItemCompose_New ButtonClickedEvent_Function \230\157\144\230\150\153\228\184\141\232\182\179\239\188\129\239\188\129\239\188\129")
    return
  end
  local _, CanSelect = self.ItemComposeSystem:GetConsumptionListByRecipeID(self.RecipeID)
  if CanSelect then
    if not self.BtnIsReset then
      self.ItemComposeSystem:AutomaticallySelectConsumables()
    else
      self.ItemComposeSystem:ResetSelectConsumables()
    end
  end
end

function c_UMG_CompositeOptions_Slider:BindEvent_Btn_Compose_ButtonClickedEvent()
  if self.IsCanSynthesized and self.ItemComposeSystem and self.IsCanClick then
    local IsSynthesized = self.ItemComposeSystem:RequestCompose(self.SynthesisCount)
    if IsSynthesized then
      _SP.Logger.LogFormat("c_UMG_CompositeOptions_Slider:SetComposeBtnDisableEnd \230\173\163\229\156\168\229\144\136\230\136\144")
      self.IsCanClick = false
      if self.CoreTickHandle == nil then
        self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
      end
      self.TickTime = 0
    end
  end
end

function c_UMG_CompositeOptions_Slider:BindEvent_Btn_Compose_NoMoney_ButtonClickedEvent()
  self:BindEvent_Btn_Compose_ButtonClickedEvent()
end

function c_UMG_CompositeOptions_Slider:RegisterComposeEndDelegate()
  self.SystemSwitchFinishHandle = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self.OnSystemGroupSwitchFinished)
end

function c_UMG_CompositeOptions_Slider:UnRegisterComposeEndDelegate()
  if self.SystemSwitchFinishHandle then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SystemSwitchFinishHandle)
    self.SystemSwitchFinishHandle = nil
  end
end

function c_UMG_CompositeOptions_Slider:OnSystemGroupSwitchFinished(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if self.IsCanClick then
    return
  end
  local GroupCategory = _SP.SystemFunctionController:GetSystemFunctionGroupCategory(SystemFunctionGroup_To)
  _SP.Logger.LogFormat("c_UMG_CompositeOptions_Slider:OnSystemGroupSwitchFinished \229\189\147\229\137\141\231\179\187\231\187\159\231\187\132 GroupCategory = " .. tostring(GroupCategory))
  if GroupCategory == _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory.Dependent then
    self:ComposeEnd()
  end
end

function c_UMG_CompositeOptions_Slider:ComposeStart()
  _SP.Logger.LogFormat("c_UMG_CompositeOptions_Slider:ComposeStart \230\173\163\229\156\168\229\144\136\230\136\144")
  self.IsCanClick = false
  if self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  self.TickTime = 0
end

function c_UMG_CompositeOptions_Slider:ComposeEnd()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.TickTime = 0
  _SP.Logger.LogFormat("c_UMG_CompositeOptions_Slider:SetComposeBtnDisableEnd \229\133\129\232\174\184\229\144\136\230\136\144")
  self.IsCanClick = true
end

function c_UMG_CompositeOptions_Slider:OnCoreTick(dt)
  self.TickTime = self.TickTime + dt
  if self.TickTime >= MaxDaleyTime then
    _SP.Logger.LogFormat("c_UMG_CompositeOptions_Slider:OnCoreTick \232\182\133\232\191\135\229\174\137\229\133\168\230\151\182\233\151\180,\230\129\162\229\164\141\231\149\140\233\157\162\229\143\175\229\144\136\230\136\144")
    self:ComposeEnd()
  end
end

function c_UMG_CompositeOptions_Slider:PlayCompositeOptionAnimation(AnimationName)
  local Animation = self.WidgetBP[AnimationName]
  if not Animation then
    return
  end
  self.WidgetBP:PlayAnimation(Animation, 0, 1, 0, 1, false)
end

function c_UMG_CompositeOptions_Slider:UpdateConsumptionContent(InConsumptionList, IsReset, NowRecipeData, ShowTabType, IsEquipCompose, EquipGroup, NowPartIndex)
  if not self.ItemComposeSystem then
    return
  end
  self.NowPartIndex = NowPartIndex or 1
  self.ShowTabType = ShowTabType
  self.SynthesisCount = 1
  self.ConsumptionList = InConsumptionList
  self.NowRecipeData = NowRecipeData
  self.IsEquipCompose = IsEquipCompose
  if not self.NowRecipeData then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local EquipList = self.NowRecipeData.List or {}
  self.RecipeID = (self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment or not self.NowRecipeData.ID) and EquipList[self.NowPartIndex] and EquipList[self.NowPartIndex].ID
  if not self.RecipeID then
    _SP.Logger.LogWarn("c_UMG_CompositeOptions_Slider:UpdateConsumptionContent RecipeID is nil")
    return
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Exchange, 0, 1, 0, 1, false)
  self.BtnIsReset = IsReset
  local MaterialTopTextID = 1880000137
  local ActiveIndex = 0
  local DataList = {}
  if self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment and not self.IsEquipCompose then
    MaterialTopTextID = 1880000139
    ActiveIndex = 1
    DataList = EquipList
  else
    DataList = InConsumptionList
    if not self.BtnIsReset and self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Materials_Select then
      MaterialTopTextID = 1880000138
    end
    local IsUnlock = self.NowRecipeData.CompositeState ~= self.ItemComposeSystem.SubModuleConfig.ECompositeState.UnLocked
    ActiveIndex = IsUnlock and 0 or 2
    self:UpdateConsumablesQuantity(self.RecipeID, NowRecipeData)
  end
  if 0 == #DataList then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.MaterialChoiceDisplayObject:UpdateConsumablesQuantity(self.RecipeID, NowRecipeData)
  self.MaterialChoiceDisplayObject:UpdateConsumptionList(MaterialTopTextID, ActiveIndex, DataList, EquipGroup, self.SynthesisCount, self.IsCanSynthesized)
  local _, CanSelect = self.ItemComposeSystem:GetConsumptionListByRecipeID(self.RecipeID)
  self:SetComposeBtnDisable(CanSelect and not self.BtnIsReset)
  self:SetWidgetLuaBindingValue("Btn_Function_Visibility", CanSelect and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Btn_Function_Text_Info_Text", self.BtnIsReset and 1880000149 or 1880000148)
  if self.WidgetBinding.VB_CompositeNumSelected_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    self.SliderObject:SetParams({
      CurCount = self.SynthesisCount,
      MaxCount = self.MaxComposeCount,
      MinCount = 1
    })
  end
end

function c_UMG_CompositeOptions_Slider:UpdateConsumablesQuantity(RecipeID, NowRecipeData)
  local ComposeType, MaxComposeCount = self.ItemComposeSystem:JudgeComposeStatus(RecipeID, true)
  local Max_Count = 0
  local Now_Count = 0
  if NowRecipeData.LimitGroupID then
    Max_Count, Now_Count = self.ItemComposeSystem:GetLimitCount(NowRecipeData.LimitGroupID)
  end
  if 0 ~= Max_Count then
    local NumberText = ""
    if 0 == Now_Count then
      NumberText = string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count)
    else
      NumberText = "<S_Yellow22_B>" .. string.format("%d", Now_Count) .. "/" .. string.format("%d", Max_Count) .. "</>"
    end
    local TextID = 1012200006
    if self.ItemComposeSystem:GetItemComposeIsWeekByID(NowRecipeData.LimitGroupID) then
      TextID = 1012200005
    end
    self:SetWidgetLuaBindingLocalizedText("RichTxtComposesizedCost_Text", TextID, nil, NumberText)
    self:SetWidgetLuaBindingValue("HorizontalBox_LimitCount_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_LimitCount_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.IsCanSynthesized = false
  if ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.None then
    return
  elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.NotChosen then
    self:SetWidgetLuaBindingValue("VB_CompositeNumSelected_Visibility", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("Switcher_SynthesizedType_ActiveWidgetIndex", 1)
    self:SetComposeBtnDisable(true)
    self:SetComposeBtnText()
  elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.CanSynthesized then
    self.MaxComposeCount = MaxComposeCount
    self:SetWidgetLuaBindingValue("VB_CompositeNumSelected_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Switcher_SynthesizedType_ActiveWidgetIndex", 1)
    self:SetComposeBtnDisable(false)
    self:ResetDisplayRestrictions()
    self.IsCanSynthesized = true
  else
    self:SetWidgetLuaBindingValue("VB_CompositeNumSelected_Visibility", UE.ESlateVisibility.Hidden)
    self:SetWidgetLuaBindingValue("Switcher_SynthesizedType_ActiveWidgetIndex", 0)
    if ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.LimitReached then
      self:SetWidgetLuaBindingValue("UMG_Common_Text_WidgetSwitcher_ActiveWidgetIndex", 1)
      self:SetWidgetLuaBindingLocalizedText("UMG_Common_Text_Text_Limited_Text", 1880000143)
    else
      self:SetWidgetLuaBindingValue("UMG_Common_Text_WidgetSwitcher_ActiveWidgetIndex", 0)
      if ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.UnLocked then
        local LockTip = self.ItemComposeSystem:GetRecipeLockTip(self.NowRecipeData.ResultItemID, self.ShowTabType == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment)
        self:SetWidgetLuaBindingValue("UMG_Common_Text_Text_Limited_Text", LockTip)
      elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.InsufficientMaterials then
        self:SetWidgetLuaBindingLocalizedText("UMG_Common_Text_Text_Limited_Text", 1880000144)
      elseif ComposeType == self.ItemComposeSystem.SubModuleConfig.ECompositeState.InsufficientCurrency then
        self:SetWidgetLuaBindingLocalizedText("UMG_Common_Text_Text_Limited_Text", 1880000145, nil, self.NowRecipeData.MoneyCostCount or 0)
      end
    end
  end
end

function c_UMG_CompositeOptions_Slider:ResetDisplayRestrictions()
  self:UpdataComposeShow()
  self.MaterialChoiceDisplayObject:UpdataConsumablesAllItem(self.SynthesisCount)
end

function c_UMG_CompositeOptions_Slider:UpdataComposeShow()
  self:SetWidgetLuaBindingLocalizedText("RichTxt_ComposeNum_Text", 1880000146, nil, string.format("%d", self.SynthesisCount))
  local MoneyCost = self.SynthesisCount * (self.NowRecipeData.MoneyCostCount or 0)
  self:SetComposeBtnText(MoneyCost)
end

function c_UMG_CompositeOptions_Slider:SetComposeBtnDisable(IsDisable)
  self.WidgetBP.Btn_Compose:WBPSetDisable(IsDisable)
  self.WidgetBP.Btn_Compose_NoMoney:WBPSetDisable(IsDisable)
  self:SetWidgetLuaBindingValue("Btn_Compose_bDisable", IsDisable)
  self:SetWidgetLuaBindingValue("Btn_Compose_NoMoney_bDisable", IsDisable)
end

function c_UMG_CompositeOptions_Slider:SetComposeBtnText(Num)
  local IsShowMoney = Num and Num > 0
  if IsShowMoney then
    local IconPath = self:GetIconPathByCurrencyType(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins)
    self.IconLoader:LoadIcon(IconPath, self, self.SetComposeCurrencyIcon)
    self:SetWidgetLuaBindingValue("Btn_Compose_Text_Currency_Text", Num)
  end
  self:SetWidgetLuaBindingValue("Btn_Compose_NoMoney_Visibility", IsShowMoney and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Compose_Visibility", IsShowMoney and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Btn_Compose_NoMoney_Text_Info_Text", 1012200007)
  self:SetWidgetLuaBindingLocalizedText("Btn_Compose_Text_Info_Text", 1012200007)
end

function c_UMG_CompositeOptions_Slider:SetComposeCurrencyIcon(IconAsset)
  if IconAsset then
    self:SetWidgetLuaBindingValue("Btn_Compose_Icon_Currency_SetBrushFromTexture", IconAsset)
  end
end

function c_UMG_CompositeOptions_Slider:GetIconPathByCurrencyType(CurrencyType)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, CurrencyType)
  if Config then
    local IconPath = Config.IconPath
    if not IconPath then
      _SP.Logger.LogCfgError("C_MoneyTable", CurrencyType, "IconPath", "c_UMG_CompositeOptions_Slider:GetIconPathByCurrencyType iconPath is nil, CurrencyType=%s", tostring(CurrencyType))
    end
    return IconPath
  end
  return ""
end

return c_UMG_CompositeOptions_Slider
