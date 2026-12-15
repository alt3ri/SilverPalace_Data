local c_UMG_Balatro_UsageSelection = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CardSuitStr = {
  "T_Balatry_Spade_",
  "T_Balatry_Heart_",
  "T_Balatry_Diamond_",
  "T_Balatry_Club_"
}
local CardRankStr = {
  "A",
  "2",
  "3",
  "4",
  "5",
  "6",
  "7",
  "8",
  "9",
  "10",
  "J",
  "Q",
  "K"
}

function c_UMG_Balatro_UsageSelection:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_SelectHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SelectHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_HandCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Cancel_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Cancel_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.UseCount = 0
  self.longPressBtns = {}
  self.BindPokerPressed = {}
  self.BindPokerReleased = {}
  self.CurPressPokerIndex = nil
  self:SetWidgetLuaBindingValue("Btn_Confirm_Key_Console_WBPText", "<RickTextImage_Input Key=\"Gamepad_Y\">")
  self:SetWidgetLuaBindingValue("Btn_Cancel_Key_Console_WBPText", "<RickTextImage_Input Key=\"Gamepad_B\">")
end

function c_UMG_Balatro_UsageSelection:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Balatro_UsageSelection:OnShow()
  self.GameController = self.ParentSubModule:GetCurGameController()
  if not self.GameController then
    _SP.Logger.LogError("c_UMG_Balatro_UsageSelection:OnShow GameController is nil")
    return
  end
  self.CurTarotIndex = self.ParentSubModule:GetCurTarotIndex()
  if not self.CurTarotIndex then
    _SP.Logger.LogError("c_UMG_Balatro_UsageSelection:OnShow CurTarotIndex is nil")
    return
  end
  local TarotList = self.GameController:GetConsumableSlots()
  if not TarotList then
    _SP.Logger.LogError("c_UMG_Balatro_UsageSelection:OnShow TarotList is nil")
    return
  end
  local TarotData = TarotList[self.CurTarotIndex]
  if not (TarotData and TarotData.Data) or not TarotData.Data.Cfg then
    _SP.Logger.LogError("c_UMG_Balatro_UsageSelection:OnShow TarotData is nil")
    return
  end
  self.UseCount = TarotData.Data.Cfg.UseCount or 0
  local DescID = TarotData.Data.Cfg.DescID
  if DescID then
    self:SetWidgetLuaBindingLocalizedText("Text_SelectHint_Text", DescID, nil, self.UseCount)
  else
    _SP.Logger.LogError("c_UMG_Balatro_UsageSelection:OnShow DescID is nil")
  end
  local HandCards = self.GameController:GetHandCards()
  if not HandCards or 0 == #HandCards then
    _SP.Logger.LogError("c_UMG_Balatro_UsageSelection:OnShow HandCards is nil or empty")
    return
  end
  self.IsPressed = false
  self.BindPokerClicked = {}
  self.ChooseCardList = {}
  self.HandCards = {}
  for i = 1, #HandCards do
    self.HandCards[#self.HandCards + 1] = HandCards[i]
  end
  local CardLen = #self.HandCards
  local CardLenLimit = self.GameController:GetHandLimit() or 8
  CardLenLimit = math.floor(CardLenLimit)
  self.WidgetBinding.Text_HandCount_Text = CardLen .. "/" .. CardLenLimit
  self.WidgetBinding.Btn_Cancel_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1690000057)
  self.WidgetBinding.Btn_Confirm_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1690000056)
  self.WidgetBinding.Btn_Confirm_bDisable = true
  if self.BindInitPoker then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitPoker)
    self.BindInitPoker = nil
  end
  self.BindInitPoker = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Hand.BP_OnEntryInitialized, self, self.OnInitPoker)
  self.WidgetBP.UniFallView_Hand:BP_SetListItems(CardLen)
end

function c_UMG_Balatro_UsageSelection:OnInitPoker(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_UsageSelection:OnInitPoker Widget is nil")
    return
  end
  Index = Index + 1
  if self.BindPokerClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindPokerClicked[Index])
    self.BindPokerClicked[Index] = nil
  end
  if self.BindPokerPressed[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindPokerPressed[Index])
    self.BindPokerPressed[Index] = nil
  end
  if self.BindPokerReleased[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindPokerReleased[Index])
    self.BindPokerReleased[Index] = nil
  end
  self.BindPokerClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnPokerClicked, Index, Widget)
  self.BindPokerPressed[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnPressed, self, self.OnPokerPressed, Index, Widget)
  self.BindPokerReleased[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnReleased, self, self.OnPokerReleased, Index, Widget)
  local longPressBtn = self.longPressBtns[Index]
  if nil == longPressBtn then
    longPressBtn = self.ParentSubModule:CreateLongPressBtns(self)
    longPressBtn:Attach(Widget.Btn_Click)
    longPressBtn:BindLongPressCallback(self, self.OnItemLongPress, Index, Widget)
    self.longPressBtns[Index] = longPressBtn
  elseif longPressBtn:GetWidget() ~= Widget.Btn_Click then
    longPressBtn:Detach()
    longPressBtn:Attach(Widget.Btn_Click)
    longPressBtn:BindLongPressCallback(self, self.OnItemLongPress, Index, Widget)
  end
  local CardData_Lua = self.HandCards[Index]
  local CardSuit = CardData_Lua.Suit or 1
  local CardRank = CardData_Lua.Number or 1
  local CardPath, CardIconName = self.ParentSubModule:OnGetConstCardPathBySuit(CardSuit)
  if CardPath and CardIconName then
    local CardIconPath = CardPath .. CardIconName .. CardRankStr[CardRank] .. "." .. CardIconName .. CardRankStr[CardRank]
    self.IconLoader:SyncLoadIcon(CardIconPath, self, self.LoadCardIcon, Index)
  end
  if Widget.FlyAnim_In then
    local FlyAnimEndTime = Widget.FlyAnim_In:GetEndTime()
    Widget:PlayAnimation(Widget.FlyAnim_In, FlyAnimEndTime)
  end
  if Widget.ClickAnimRe then
    Widget:PlayAnimation(Widget.ClickAnimRe)
  end
  if Widget.ResetCard then
    Widget:PlayAnimation(Widget.ResetCard)
  end
  local CardChipValue = CardData_Lua:GetCardChipValue()
  Widget.Bubble_Hand.Text_Basics_Num:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000030), CardChipValue))
  Widget.Bubble_Hand.Text_Basics_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000027))
  Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Icon_Buff:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Icon_SilverLiquid:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.VerticalBox_62:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Modifier_Foil:SetVisibility(UE.ESlateVisibility.Collapsed)
  local BuffType = CardData_Lua.BuffType
  if not BuffType then
    return
  end
  local BuffConfig = CardData_Lua:GetBuffConfig(BuffType)
  if not BuffConfig or 0 == _SP.SPUtil.CountTableNum(BuffConfig) then
    return
  end
  Widget.Bubble_Hand.VerticalBox_62:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if BuffType == _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff.GoldCard then
    Widget.Bubble_Hand.Gold:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Bubble_Hand.Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget.Bubble_Hand.Others:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Foil:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Text_Desc_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local BuffDesc = ""
  if BuffConfig.Param and BuffConfig.Param[1] then
    BuffDesc = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(BuffConfig.DescID[1]), table.unpack(BuffConfig.Param))
  else
    BuffDesc = _SP.MultiLanguageManager:GetLanguageTransData(BuffConfig.DescID[1])
  end
  Widget.Bubble_Hand.Text_Desc_Tips:SetText(BuffDesc)
  local isStone = BuffType == _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff.StoneCard
  if not isStone then
    Widget.Bubble_Hand.Text_Basics_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Hand.Text_Basics_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Bubble_Hand.Text_Basics_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Hand.Text_Basics_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local BuffName = BuffConfig.CaseName
  Widget.Bubble_Hand.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Bubble_Hand.Modifier_Sticker.SW_Bg:SetActiveWidgetIndex(2)
  Widget.Bubble_Hand.Modifier_Sticker.Text_Modifier:SetText(_SP.MultiLanguageManager:GetLanguageTransData(BuffName))
  local BuffIcon = isStone and BuffConfig.MaterialPath or BuffConfig.BuffImgPath
  if isStone then
    Widget.Icon_SilverLiquid:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local ImgWidgetM = Widget.Icon_SilverLiquid:GetDynamicMaterial()
    if ImgWidgetM then
      ImgWidgetM:SetScalarParameterValue("DissolveProgress", 1)
    end
  elseif BuffIcon then
    self.IconLoader:LoadIcon(BuffIcon, self, self.LoadBuffIcon, Index, isStone)
  end
end

function c_UMG_Balatro_UsageSelection:OnPokerClicked(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnPokerClicked Widget is nil")
    return
  end
  if self.IsPressed then
    return
  end
  local hasChoose = 0
  for k, v in ipairs(self.ChooseCardList) do
    if v == Index then
      hasChoose = k
      break
    end
  end
  if hasChoose > 0 then
    table.remove(self.ChooseCardList, hasChoose)
  else
    local ChooseCardCount = #self.ChooseCardList
    if 5 == ChooseCardCount then
      return
    end
    table.insert(self.ChooseCardList, Index)
  end
  local isShowSpace = hasChoose > 0
  if Widget.ClickAnim then
    if not isShowSpace then
      Widget:PlayAnimation(Widget.ClickAnim)
    else
      Widget:PlayAnimationReverse(Widget.ClickAnim)
    end
  end
  local ChooseCardCount = #self.ChooseCardList
  if ChooseCardCount > 0 and ChooseCardCount <= self.UseCount then
    self.WidgetBinding.Btn_Confirm_bDisable = false
  else
    self.WidgetBinding.Btn_Confirm_bDisable = true
  end
end

function c_UMG_Balatro_UsageSelection:OnPokerPressed(DeleID, Index, Widget, CardData)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnPokerPressed Widget is nil")
    return
  end
  self.IsPressed = false
end

function c_UMG_Balatro_UsageSelection:OnPokerReleased(DeleID, Index, Widget, CardData)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnPokerReleased Widget is nil")
    return
  end
  if Widget.Bubble_Hand then
    Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Balatro_UsageSelection:OnItemLongPress(Index, Widget)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnItemLongPress Widget is nil")
    return
  end
  self.IsPressed = true
  if self.CurPressPokerIndex ~= Index then
    if Widget.Bubble_Hand then
      Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.CurPressPokerIndex then
      local LastWidget = self.WidgetBP.UniFallView_Hand:GetEntryWidgetFromItem(self.CurPressPokerIndex - 1)
      if LastWidget and LastWidget.Bubble_Hand then
        LastWidget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    self.CurPressPokerIndex = Index
  elseif Widget.Bubble_Hand then
    Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Balatro_UsageSelection:LoadCardIcon(Image, Index)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadCardIcon Image is nil")
    return
  end
  local Widget = self.WidgetBP.UniFallView_Hand:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.Icon_Hand:SetBrushFromTexture(Image)
  end
end

function c_UMG_Balatro_UsageSelection:LoadBuffIcon(Image, Index, isStone)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadBuffIcon Image is nil")
    return
  end
  local Widget = self.WidgetBP.UniFallView_Hand:GetEntryWidgetFromItem(Index - 1)
  if not Widget or not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadBuffIcon Widget is nil")
    return
  end
  Widget.Icon_Buff:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if isStone then
  else
    local ImgWidgetM = Widget.Icon_Buff:GetDynamicMaterial()
    if ImgWidgetM then
      ImgWidgetM:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_Balatro_UsageSelection:OnHidden()
  if self.BindInitPoker then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitPoker)
    self.BindInitPoker = nil
  end
  for _, v in pairs(self.BindPokerPressed) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindPokerPressed = {}
  for _, v in pairs(self.BindPokerReleased) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindPokerReleased = {}
  for _, v in pairs(self.BindPokerClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, btn in pairs(self.longPressBtns) do
    btn:Detach()
    btn:UnBindLongPressCallback()
    self.ParentSubModule:DestroyLongPressBtns(btn)
  end
  self.longPressBtns = {}
  self.BindPokerClicked = {}
  self.WidgetBP.UniFallView_Hand:ClearItems()
end

function c_UMG_Balatro_UsageSelection:BindEvent_Btn_Cancel_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Balatro_UsageSelection:BindEvent_Btn_Confirm_ButtonClickedEvent()
  if not (self.CurTarotIndex and self.ChooseCardList) or 0 == #self.ChooseCardList then
    _SP.Logger.LogWarn("c_UMG_Balatro_UsageSelection:BindEvent_Btn_Confirm_ButtonClickedEvent ChooseCardList is nil")
    return
  end
  if #self.ChooseCardList > self.UseCount then
    _SP.Logger.Log("c_UMG_Balatro_UsageSelection:BindEvent_Btn_Confirm_ButtonClickedEvent ChooseCardList count is more than UseCount")
    return
  end
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ParentSubModule:BalatroUseItem(self.ChooseCardList)
  self.ChooseCardList = {}
end

return c_UMG_Balatro_UsageSelection
