local UMG_Balatro_Tarot_CardSlot = {}
local TarotRareNames = {
  1690000033,
  1690000034,
  1690000035,
  1690000036
}

function UMG_Balatro_Tarot_CardSlot:OnConstruct(ParentSubModule, Widget)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.GameController = self.ParentSubModule:GetCurGameController()
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_Balatro_Tarot_CardSlot")
  self.BindTarotClicked = {}
  self.BindTarotSellClicked = {}
  self.BindTarotUseClicked = {}
  self.TarotCardTable = {}
  self.TarotList = {}
  self.BindLinkClicked = {}
  self.isHideTarot = false
  self.isUseNavigation = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.BindPlaySellAnim = self.ParentSubModule:RegisterPlaySellAnimationDelegate(self, self.OnPlaySellAnimEvent)
  self.BindUpdateCards = self.ParentSubModule:RegisterUpdateCardsDelegate(self, self.OnUpdateCardsEvent)
end

function UMG_Balatro_Tarot_CardSlot:OnShowTarotCards(TarotCardList, IsShop)
  local MaxTarotSlots = self.GameController:GetMaxConsumableSlots()
  MaxTarotSlots = math.floor(MaxTarotSlots)
  self.IsShop = IsShop
  if not TarotCardList or 0 == _SP.SPUtil.CountTableNum(TarotCardList) then
    self.Widget.Text_Count:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000078), 0, MaxTarotSlots))
    self.TarotList = {}
  else
    self.IsAdd = false
    if self.TarotList and #self.TarotList < #TarotCardList then
      self.IsAdd = true
    end
    self.TarotList = {}
    for _, v in ipairs(TarotCardList) do
      table.insert(self.TarotList, v)
    end
  end
  local CardLen = #self.TarotList
  self.Widget.Text_Count:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000078), CardLen, MaxTarotSlots))
  if self.SoldIndex ~= nil and #self.TarotCardTable > 0 then
    self.ParentSubModule:ExecutePlaySellAnimation("Tarot")
  else
    self:OnUpdateCards()
  end
end

function UMG_Balatro_Tarot_CardSlot:OnPlaySellAnimEvent(CardType)
  if "Tarot" == CardType then
    self:OnPlaySellAnimation()
  end
end

function UMG_Balatro_Tarot_CardSlot:OnUpdateCardsEvent(CardType)
  if "Tarot" == CardType then
    self:OnUpdateCards()
  end
end

function UMG_Balatro_Tarot_CardSlot:OnPlaySellAnimation()
  local Widget = self.TarotCardTable[self.SoldIndex] and self.TarotCardTable[self.SoldIndex].EntryWidget or nil
  if Widget then
    Widget:PlayAnimation(Widget.FlyAnim_Out)
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_Out)
  end
  self.SoldIndex = nil
end

function UMG_Balatro_Tarot_CardSlot:OnUpdateCards()
  self.isHideTarot = true
  self.CurTarotIndex = nil
  self.ParentSubModule:OnSetShopClickVisibility(false)
  self.TarotCardTable = self.Widget.CardPanel_TarotCard:SetListItems(self.TarotList):ToTable()
  for _, v in pairs(self.BindTarotClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindTarotClicked = {}
  for _, v in pairs(self.BindTarotSellClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindTarotSellClicked = {}
  for i = 1, #self.TarotCardTable do
    if self.TarotCardTable[i].EntryWidget then
      self:OnInitTarot(i, self.TarotCardTable[i].EntryWidget)
    end
  end
end

function UMG_Balatro_Tarot_CardSlot:OnInitTarot(Index, Widget)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnInitTarot Widget is nil")
    return
  end
  if self.IsAdd and #self.TarotList == Index then
    Widget:PlayAnimation(Widget.FlyAnim_In)
  end
  local TarotCard = self.TarotList[Index]
  if not TarotCard or not TarotCard.Data then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnInitTarot TarotCard is nil")
    return
  end
  local TarotConfig = TarotCard.Data.Cfg
  if not TarotConfig then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnInitTarot TarotConfig is nil")
    return
  end
  if self.BindTarotClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTarotClicked[Index])
    self.BindTarotClicked[Index] = nil
  end
  self.BindTarotClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTarotClicked, Index, Widget)
  if self.BindTarotSellClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTarotSellClicked[Index])
    self.BindTarotSellClicked[Index] = nil
  end
  self.BindTarotSellClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Bubble_Card.Btn_Sell.Btn_Click.OnClicked, self, self.OnTarotSellClicked, Index)
  if self.BindTarotUseClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTarotUseClicked[Index])
    self.BindTarotUseClicked[Index] = nil
  end
  self.BindTarotUseClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Bubble_Card.Btn_Use.Btn_Click.OnClicked, self, self.OnTarotUseClicked, Index)
  if self.BindLinkClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindLinkClicked[Index])
    self.BindLinkClicked[Index] = nil
  end
  self.BindLinkClicked[Index] = _SP.DelegateEntry:RegisterCPPDelegate_String(Widget.Bubble_Card.Text_Description.OnHyperLinkClicked, self, self.OnTarotLinkClicked, Index)
  Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Card.Btn_Use:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Bubble_Card.Btn_Use.SW_State:SetActiveWidgetIndex(0)
  Widget.Bubble_Card.Btn_Use.Text_Use_Able:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000052))
  Widget.Bubble_Card.Btn_Use.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  local TarotIcon = TarotConfig.DescImgPath
  if TarotIcon then
    self.IconLoader:LoadIcon(TarotIcon, self, self.LoadTarotIcon, Index)
  end
  local TarotRare = TarotConfig.Quality
  if TarotRare then
    local TarotRareName = _SP.MultiLanguageManager:GetLanguageTransData(TarotRareNames[TarotRare]) or "none"
    Widget.Bubble_Card.Tag_Tarot.Text_Rarity:SetText(TarotRareName)
    local RareColorList = Widget.Bubble_Card.Tag_Tarot.BgColor:ToTable()
    local RareColor = RareColorList[TarotConfig.Quality - 1]
    if RareColor then
      Widget.Bubble_Card.Tag_Tarot.Img_Bg:SetColorAndOpacity(RareColor)
    end
  else
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnInitTarot TarotQuality is nil")
  end
  local TarotName = TarotConfig.CardName or 1691000011
  Widget.Bubble_Card.Text_CardName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TarotName))
  local TarotDesc = TarotConfig.DescID or 1691000012
  local TarotParam = TarotConfig.UseCount or 20
  if self.IsShop and TarotConfig.UseCount then
    Widget.Bubble_Card.Btn_Use.SW_State:SetActiveWidgetIndex(1)
    Widget.Bubble_Card.Btn_Use.Text_Use_Disable:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000052))
    Widget.Bubble_Card.Btn_Use.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Bubble_Card.Btn_Use.SW_State:SetActiveWidgetIndex(0)
    Widget.Bubble_Card.Btn_Use.Text_Use_Able:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000052))
    Widget.Bubble_Card.Btn_Use.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  end
  local TarotDescText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(TarotDesc), TarotParam)
  Widget.Bubble_Card.Text_Description:SetText(TarotDescText)
  local TarotPrice = TarotConfig.SellPrice or 0
  Widget.Bubble_Card.Btn_Sell.Text_Currency:SetText(TarotPrice)
  Widget.Bubble_Card.Btn_Sell.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000077))
  local isShowInput = self.isUseNavigation and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.Bubble_Card.Btn_Sell.UMG_InputPrompt:SetVisibility(isShowInput)
  Widget.Bubble_Card.Btn_Use.UMG_InputPrompt:SetVisibility(isShowInput)
end

function UMG_Balatro_Tarot_CardSlot:LoadTarotIcon(Image, Index)
  if not Image then
    _SP.Logger.LogError("UMG_Balatro_Tarot_CardSlot:LoadTarotIcon Image is nil")
    return
  end
  local entry = self.TarotCardTable and self.TarotCardTable[Index]
  local Widget = entry and entry.EntryWidget or nil
  if Widget then
    local IconWidget = Widget.Icon_Tarot:GetDynamicMaterial()
    if IconWidget then
      IconWidget:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function UMG_Balatro_Tarot_CardSlot:OnTarotClicked(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("UMG_Balatro_Tarot_CardSlot:OnTarotClicked Widget is nil")
    return
  end
  self.ParentSubModule:HideTips("TarotCard")
  local EndTime = Widget.Select:GetEndTime()
  if self.CurTarotIndex and self.CurTarotIndex ~= Index then
    local entry = self.TarotCardTable[self.CurTarotIndex]
    local LastWidget = entry and entry.EntryWidget or nil
    if not self.isHideTarot and LastWidget then
      LastWidget:PlayAnimationReverse(LastWidget.Select, EndTime)
      LastWidget.Bubble_Card:PlayAnimation(LastWidget.Bubble_Card.Common_Out)
      LastWidget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_In)
    Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:PlayAnimation(Widget.Select)
    self.isHideTarot = false
  elseif self.CurTarotIndex == Index then
    local AnmationName = self.isHideTarot and "Common_In" or "Common_Out"
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card[AnmationName])
    if self.isHideTarot then
      Widget:PlayAnimation(Widget.Select)
      Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Visible)
      self.isHideTarot = false
    else
      Widget:PlayAnimationReverse(Widget.Select, EndTime)
      Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.isHideTarot = true
    end
  else
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_In)
    Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:PlayAnimation(Widget.Select)
    self.isHideTarot = false
  end
  self.ParentSubModule:OnSetShopClickVisibility(not self.isHideTarot)
  self.CurTarotIndex = Index
end

function UMG_Balatro_Tarot_CardSlot:OnTarotSellClicked(DelegateID, Index, Widget)
  local TarotCard = self.TarotList[Index]
  if not TarotCard or not TarotCard.Data then
    _SP.Logger.LogError("UMG_Balatro_Tarot_CardSlot:OnInitTarot TarotCard is nil")
    return
  end
  local TarotConfig = TarotCard.Data.Cfg
  if not TarotConfig then
    _SP.Logger.LogError("UMG_Balatro_Tarot_CardSlot:OnInitTarot TarotConfig is nil")
    return
  end
  local isSellSuccess = self.LogicDriver:Req_BalatroSellItem(_SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot, TarotCard.Data.ID)
  if not isSellSuccess then
    _SP.Logger.LogWarn("UMG_Balatro_Tarot_CardSlot:OnTarotSellClicked SellConsumable failed")
    return
  end
  self.SoldIndex = Index
end

function UMG_Balatro_Tarot_CardSlot:OnTarotUseClicked(DelegateID, Index, Widget)
  local TarotCard = self.TarotList[Index]
  if not TarotCard or not TarotCard.Data then
    _SP.Logger.LogError("UMG_Balatro_Tarot_CardSlot:OnTarotUseClicked  TarotCard is nil")
    return
  end
  local TarotConfig = TarotCard.Data.Cfg
  if not TarotConfig then
    _SP.Logger.LogError("UMG_Balatro_Tarot_CardSlot:OnTarotUseClicked  TarotConfig is nil")
    return
  end
  if not TarotConfig.UseCount then
    self.LogicDriver:Req_BalatroUseItem(Index, {})
    return
  end
  self.ParentSubModule:SetCurTarotConfig(TarotConfig, Index)
end

function UMG_Balatro_Tarot_CardSlot:NotUseTarot()
  if not self.CurTarotIndex then
    return
  end
  local entry = self.TarotCardTable[self.CurTarotIndex]
  local LastWidget = entry and entry.EntryWidget or nil
  if not LastWidget then
    return
  end
  local EndTime = LastWidget.Select:GetEndTime()
  if LastWidget then
    LastWidget.Bubble_Card:PlayAnimation(LastWidget.Bubble_Card.Common_Out)
    LastWidget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
    LastWidget:PlayAnimationReverse(LastWidget.Select, EndTime)
  end
  self.CurTarotIndex = nil
  self.isHideTarot = true
  self.ParentSubModule:OnSetShopClickVisibility(false)
end

function UMG_Balatro_Tarot_CardSlot:OnTarotLinkClicked(DelegateID, HyperLinkContent, ItemIndex)
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local Params = {}
    Params[#Params + 1] = {ID = AnnotationId}
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {"Balatro"})
  end
end

function UMG_Balatro_Tarot_CardSlot:OnHideTarot()
  if self.TarotCardTable == nil or 0 == #self.TarotCardTable or not self.CurTarotIndex then
    return
  end
  if self.isHideTarot then
    return
  end
  local Widget = self.TarotCardTable[self.CurTarotIndex] and self.TarotCardTable[self.CurTarotIndex].EntryWidget or nil
  if Widget and Widget.Bubble_Card then
    local EndTime = Widget.Select:GetEndTime()
    Widget:PlayAnimationReverse(Widget.Select, EndTime)
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_Out)
    Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.CurTarotIndex = nil
  self.isHideTarot = true
  self.ParentSubModule:OnSetShopClickVisibility(not self.isHideTarot)
end

function UMG_Balatro_Tarot_CardSlot:OnInputDeviceChanged(InputDeviceType)
  if self.TarotCardTable == nil or 0 == #self.TarotCardTable then
    return
  end
  local isShowInput = 2 == InputDeviceType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.isUseNavigation = 2 == InputDeviceType
  for i = 1, #self.TarotCardTable do
    if self.TarotCardTable[i] and self.TarotCardTable[i].EntryWidget then
      self.TarotCardTable[i].EntryWidget.Bubble_Card.Btn_Sell.UMG_InputPrompt:SetVisibility(isShowInput)
      self.TarotCardTable[i].EntryWidget.Bubble_Card.Btn_Use.UMG_InputPrompt:SetVisibility(isShowInput)
    end
  end
end

function UMG_Balatro_Tarot_CardSlot:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  for _, v in pairs(self.BindTarotClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindTarotClicked = {}
  for _, v in pairs(self.BindTarotSellClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindTarotSellClicked = {}
  for _, v in pairs(self.BindLinkClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
  end
  self.BindLinkClicked = {}
  for _, v in pairs(self.BindTarotUseClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindTarotUseClicked = {}
  if self.BindPlaySellAnim then
    self.ParentSubModule:UnRegisterPlaySellAnimationDelegate(self.BindPlaySellAnim)
    self.BindPlaySellAnim = nil
  end
  if self.BindUpdateCards then
    self.ParentSubModule:UnRegisterUpdateCardsDelegate(self.BindUpdateCards)
    self.BindUpdateCards = nil
  end
  self.TarotCardTable = nil
  self.Widget.CardPanel_TarotCard:ClearItems()
  self.Widget = nil
  self.ParentSubModule = nil
end

function UMG_Balatro_Tarot_CardSlot:FindTarotCardBtnWidget(index)
  if self.TarotCardTable and self.TarotCardTable[index] and self.TarotCardTable[index].EntryWidget then
    return self.TarotCardTable[index].EntryWidget.Btn_Click
  end
  return nil
end

function UMG_Balatro_Tarot_CardSlot:FindTarotUseBtnWidget(index)
  if self.TarotCardTable and self.TarotCardTable[index] and self.TarotCardTable[index].EntryWidget and self.TarotCardTable[index].EntryWidget.Bubble_Card and self.TarotCardTable[index].EntryWidget.Bubble_Card.Btn_Use then
    return self.TarotCardTable[index].EntryWidget.Bubble_Card.Btn_Use.Btn_Click
  end
  return nil
end

return UMG_Balatro_Tarot_CardSlot
