local UMG_Balatro_Joker_CardSlot = {}
local JokerRareNames = {
  1690000033,
  1690000034,
  1690000035,
  1690000036
}

function UMG_Balatro_Joker_CardSlot:OnConstruct(ParentSubModule, Widget, OwnerWidget)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.OwnerWidget = OwnerWidget
  self.Popup = self.ParentSubModule:GetOtherSubModule("Popup")
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.GameController = self.ParentSubModule:GetCurGameController()
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_Balatro_Joker_CardSlot")
  self.BindJokerClicked = {}
  self.BindJokerSellClicked = {}
  self.BindLinkClicked = {}
  self.JokerCardTable = {}
  self.JokerList = {}
  self.isHideJoker = false
  self.SoldIndex = nil
  self.BindJokerDragStart = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.Widget.CardPanel_Joker.OnCardDragStarted, self, self.OnJokerDragStarted)
  self.BindJokerDragOver = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.Widget.CardPanel_Joker.OnCardDragEnded, self, self.OnJokerDragEnded)
  self.isUseNavigation = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.BindPlaySellAnim = self.ParentSubModule:RegisterPlaySellAnimationDelegate(self, self.OnPlaySellAnimEvent)
  self.BindUpdateCards = self.ParentSubModule:RegisterUpdateCardsDelegate(self, self.OnUpdateCardsEvent)
end

function UMG_Balatro_Joker_CardSlot:OnJokerDragStarted(DeleID, CardID)
  self.MoveJokerIndex = 0
  if not CardID then
    return
  end
  self.ParentSubModule:HideTips()
  local CardData = self.Widget.CardPanel_Joker:GetCardDataByID(CardID)
  if not CardData then
    return
  end
  self.MoveJokerIndex = self.Widget.CardPanel_Joker:GetIndexFromItem(CardData)
  self.ParentSubModule:HideTips("JokerCard")
end

function UMG_Balatro_Joker_CardSlot:OnJokerDragEnded(DeleID, CardID)
  if not CardID then
    return
  end
  local CardData = self.Widget.CardPanel_Joker:GetCardDataByID(CardID)
  if not CardData then
    return
  end
  local MoveJokerIndex = self.Widget.CardPanel_Joker:GetIndexFromItem(CardData)
  local JokerCardWidget = {}
  JokerCardWidget = self.JokerCardTable[self.MoveJokerIndex + 1]
  table.remove(self.JokerCardTable, self.MoveJokerIndex + 1)
  table.insert(self.JokerCardTable, MoveJokerIndex + 1, JokerCardWidget)
  local JokerCardData = {}
  JokerCardData = self.JokerList[self.MoveJokerIndex + 1]
  table.remove(self.JokerList, self.MoveJokerIndex + 1)
  table.insert(self.JokerList, MoveJokerIndex + 1, JokerCardData)
  for i = 1, #self.JokerCardTable do
    if self.JokerCardTable[i] and self.JokerCardTable[i].EntryWidget then
      self:OnInitJoker(i, self.JokerCardTable[i].EntryWidget)
    end
  end
  local newJokerIDs = {}
  for i = 1, #self.JokerList do
    if self.JokerList[i] and self.JokerList[i].JokerID then
      newJokerIDs[#newJokerIDs + 1] = self.JokerList[i].JokerID
    end
  end
  self.ParentSubModule:SetCurJokerIDs(newJokerIDs, true)
end

function UMG_Balatro_Joker_CardSlot:OnShowJokerCards(JokerCardList)
  local MaxJokerSlots = self.ParentSubModule:GetMaxJokerSlots()
  MaxJokerSlots = math.floor(MaxJokerSlots)
  self.IsAdd = false
  if #self.JokerList < #JokerCardList then
    self.IsAdd = true
  end
  if #self.JokerList > 0 then
    local isSame = true
    if #self.JokerList ~= #JokerCardList then
      isSame = false
    else
      for i = 1, #self.JokerList do
        if self.JokerList[i].JokerID ~= JokerCardList[i].JokerID or self.JokerList[i].Edition ~= JokerCardList[i].Edition or self.JokerList[i].IsEternal ~= JokerCardList[i].IsEternal then
          isSame = false
        end
      end
    end
    if isSame then
      return
    end
  end
  if 0 == #self.JokerList and 0 == #JokerCardList then
    self.Widget.Text_Count:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000045), 0, MaxJokerSlots))
    return
  end
  self.JokerList = {}
  if not JokerCardList or 0 == _SP.SPUtil.CountTableNum(JokerCardList) then
    self.Widget.Text_Count:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000045), 0, MaxJokerSlots))
  else
    for _, v in ipairs(JokerCardList) do
      table.insert(self.JokerList, v)
    end
  end
  local CardLen = #self.JokerList
  self.Widget.Text_Count:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000045), CardLen, MaxJokerSlots))
  if self.SoldIndex ~= nil and #self.JokerCardTable > 0 then
    self.ParentSubModule:ExecutePlaySellAnimation("Joker")
  else
    self:OnUpdateCards()
  end
end

function UMG_Balatro_Joker_CardSlot:OnPlaySellAnimEvent(CardType)
  if "Joker" == CardType then
    self:OnPlaySellAnimation()
  end
end

function UMG_Balatro_Joker_CardSlot:OnUpdateCardsEvent(CardType)
  if "Joker" == CardType then
    self:OnUpdateCards()
  end
end

function UMG_Balatro_Joker_CardSlot:OnPlaySellAnimation()
  local Widget = self.JokerCardTable[self.SoldIndex] and self.JokerCardTable[self.SoldIndex].EntryWidget or nil
  if Widget then
    Widget:PlayAnimation(Widget.FlyAnim_Out)
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_Out)
  end
  self.SoldIndex = nil
end

function UMG_Balatro_Joker_CardSlot:OnUpdateCards()
  if not self.ParentSubModule then
    return
  end
  self.CurJokerIndex = nil
  self.isHideJoker = true
  self.ParentSubModule:OnSetShopClickVisibility(false)
  local JokerIDs = {}
  for i = 1, #self.JokerList do
    if self.JokerList[i] and self.JokerList[i].JokerID then
      JokerIDs[#JokerIDs + 1] = self.JokerList[i].JokerID
    end
  end
  self.ParentSubModule:SetCurJokerIDs(JokerIDs, false)
  self.JokerCardTable = self.Widget.CardPanel_Joker:SetListItems(self.JokerList):ToTable()
  for _, v in pairs(self.BindJokerClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindJokerClicked = {}
  for _, v in pairs(self.BindJokerSellClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindJokerSellClicked = {}
  for i = 1, #self.JokerCardTable do
    if self.JokerCardTable[i].EntryWidget then
      self:OnInitJoker(i, self.JokerCardTable[i].EntryWidget)
    end
  end
end

function UMG_Balatro_Joker_CardSlot:OnInitJoker(Index, Widget)
  if not Widget then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnInitJoker Widget is nil")
    return
  end
  if self.IsAdd and #self.JokerList == Index then
    self.IsAdd = false
    Widget:PlayAnimation(Widget.FlyAnim_In)
  end
  self.ParentSubModule:SetCurJokerWidgets(Index, Widget)
  local JokerCard = self.JokerList[Index]
  if not JokerCard or not JokerCard.JokerID then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnInitJoker JokerCard is nil")
    return
  end
  local JokerConfig = self.ParentSubModule:GetJokerConfig(JokerCard.JokerID)
  if not JokerConfig then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnInitJoker JokerConfig is nil")
    return
  end
  UE.USPUIFunctionLibrary.TriggerInvalidate()
  if Widget.Bubble_Card.Btn_Sell then
    Widget.Bubble_Card.Btn_Sell:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.BindJokerClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindJokerClicked[Index])
    self.BindJokerClicked[Index] = nil
  end
  self.BindJokerClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnJokerClicked, Index, Widget)
  if self.BindJokerSellClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindJokerSellClicked[Index])
    self.BindJokerSellClicked[Index] = nil
  end
  self.BindJokerSellClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Bubble_Card.Btn_Sell.Btn_Click.OnClicked, self, self.OnJokerSellClicked, Index, Widget)
  local JokerIcon = JokerConfig.DescImgPath
  if JokerIcon then
    self.IconLoader:LoadIcon(JokerIcon, self, self.LoadJokerIcon, Widget)
  end
  if Widget.Bubble_Card.Root then
    Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.BindLinkClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindLinkClicked[Index])
    self.BindLinkClicked[Index] = nil
  end
  self.BindLinkClicked[Index] = _SP.DelegateEntry:RegisterCPPDelegate_String(Widget.Bubble_Card.Text_Description.OnHyperLinkClicked, self, self.OnJokerLinkClicked, Widget)
  local JokerRare = JokerConfig.Quality
  if JokerRare then
    local JokerRareName = _SP.MultiLanguageManager:GetLanguageTransData(JokerRareNames[JokerRare]) or "none"
    Widget.Bubble_Card.Tag_Rarity.Text_Rarity:SetText(JokerRareName)
    local RareColorList = Widget.Bubble_Card.Tag_Rarity.BgColor:ToTable()
    local RareColor = RareColorList[JokerConfig.Quality]
    if RareColor then
      Widget.Bubble_Card.Tag_Rarity.Img_Bg:SetColorAndOpacity(RareColor)
    end
  else
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnInitJoker JokerQuality is nil")
  end
  local JokerName = JokerConfig.CardName or 1691000011
  Widget.Bubble_Card.Text_CardName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerName))
  local JokerDesc = JokerConfig.DescID or 1691000012
  local GameManager = self.GameController:GetGameManager()
  if not GameManager then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnJokerClicked GameManager is nil")
    return
  end
  local JokerDescParams = JokerCard:GetJokerDescParams(self.GameController and self.GameController.GameManager or nil)
  local Params = table.unpack(JokerDescParams)
  local JokerDescText = _SP.MultiLanguageManager:GetLanguageTransData(JokerDesc)
  if Params then
    JokerDescText = _SP.LocalizeUtil.FormatText(JokerDescText, table.unpack(JokerDescParams))
  end
  local PopupLinkText = _SP.UIUtil.FormatAnnotation_PopupLink(JokerDescText)
  if Widget.Bubble_Card.Text_Description then
    Widget.Bubble_Card.Text_Description:SetText(_SP.RichTextUtil.TryRichTextConversation(PopupLinkText))
  end
  if string.match(JokerDescText, "<hyperlink(.-)>(.-)</>") then
    _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  else
    _SP.UIManager:SetNavigationContextId(Widget, 0, false)
  end
  local JokerEdition = JokerCard.Edition or 1
  local JokerPrice = JokerCard.SalePrice
  if not JokerPrice then
    local lc_B_JokerBase = require("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
    JokerPrice = lc_B_JokerBase._PickPriceByEdition(JokerConfig.SellPrice, JokerEdition)
  end
  Widget.Bubble_Card.Btn_Sell.Text_Currency:SetText(JokerPrice)
  Widget.Bubble_Card.Btn_Sell.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000077))
  Widget.Bubble_Card.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
  local IsEternal = JokerCard.IsEternal
  if IsEternal then
    Widget.Bubble_Card.Img_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Card.Btn_Sell:WBPSetDisableNotHit(true)
    Widget.Bubble_Card.Desc:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Card.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Card.Modifier_Sticker.SW_Bg:SetActiveWidgetIndex(1)
    Widget.Icon_Sticker:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Card.Modifier_Sticker.Text_Modifier:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1696000011))
    Widget.Bubble_Card.Text_Desc_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1696000012))
  else
    Widget.Bubble_Card.Btn_Sell:WBPSetDisableNotHit(false)
    Widget.Bubble_Card.Desc:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Icon_Sticker:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Card.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if JokerEdition > 1 then
    Widget.Bubble_Card.Img_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local EditionNameText = self.ParentSubModule:OnGetConstJokerEffectName(JokerEdition - 1)
    Widget.Bubble_Card.Value:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Card.Modifier_Foil.Text_Modifier:SetText(EditionNameText)
    Widget.Bubble_Card.Modifier_Foil:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local EditionValue, EditionText = self.ParentSubModule:GetCardTypeValue(JokerEdition)
    if not EditionValue or not EditionText then
      _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnInitJoker EditionValue or EditionText is nil JokerEdition:" .. JokerEdition)
      return
    end
    Widget.Bubble_Card.Text_Value_Tips:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(EditionText), EditionValue))
    Widget.Bubble_Card.Text_Value_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Card.Modifier_Foil.SW_Bg:SetActiveWidgetIndex(0)
    local BGMaterial = self.ParentSubModule:GetCardBGMaterial(JokerEdition)
    if BGMaterial[1] then
      self.IconLoader:LoadIcon(BGMaterial[1], self, self.LoadBGMaterial, Widget)
    end
  else
    Widget.Bubble_Card.Value:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Card.Modifier_Foil:SetVisibility(UE.ESlateVisibility.Collapsed)
    if Widget.BGMaterial then
      Widget.Img_Card_Bg:SetBrushFromMaterial(Widget.BGMaterial)
    end
  end
  local isShowInput = self.isUseNavigation and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.Bubble_Card.Btn_Sell.UMG_InputPrompt:SetVisibility(isShowInput)
end

function UMG_Balatro_Joker_CardSlot:LoadJokerIcon(Image, Widget)
  if not Image or not Widget then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:LoadJokerIcon Image is nil")
    return
  end
  Widget.Icon_Joker:SetBrushFromTexture(Image)
end

function UMG_Balatro_Joker_CardSlot:LoadBGMaterial(Image, Widget)
  if not Image or not Widget then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:LoadBGMaterial Image is nil")
    return
  end
  Widget.Img_Card_Bg:SetBrushFromMaterial(Image)
end

function UMG_Balatro_Joker_CardSlot:OnJokerClicked(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnJokerClicked Widget is nil")
    return
  end
  if self.bJokerLinkTipsOpen then
    self:OnJokerLinkClickedClose()
    return
  end
  UE.USPUIFunctionLibrary.TriggerInvalidate()
  self.ParentSubModule:HideTips("JokerCard")
  local EndTime = Widget.Select:GetEndTime()
  if self.CurJokerIndex and self.CurJokerIndex ~= Index then
    if self.JokerCardTable[self.CurJokerIndex] then
      if not self.isHideJoker then
        local LastWidget = self.JokerCardTable[self.CurJokerIndex].EntryWidget
        if LastWidget then
          LastWidget:PlayAnimationReverse(LastWidget.Select, EndTime)
          LastWidget.Bubble_Card:PlayAnimation(LastWidget.Bubble_Card.Common_Out)
          LastWidget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
      Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_In)
      Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Visible)
      Widget:PlayAnimation(Widget.Select)
      self.isHideJoker = false
    end
  elseif self.CurJokerIndex == Index then
    local AnmationName = self.isHideJoker and "Common_In" or "Common_Out"
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card[AnmationName])
    if self.isHideJoker then
      Widget:PlayAnimation(Widget.Select)
      Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Visible)
      self.isHideJoker = false
    else
      Widget:PlayAnimationReverse(Widget.Select, EndTime)
      Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.isHideJoker = true
    end
  else
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_In)
    Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Visible)
    Widget:PlayAnimation(Widget.Select)
    self.isHideJoker = false
  end
  self.CurJokerIndex = Index
  if self.IsUseNavigation then
    Widget.Bubble_Card.Btn_Sell.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.ParentSubModule:OnSetShopClickVisibility(not self.isHideJoker)
  local JokerCard = self.JokerList[Index]
  local GameManager = self.GameController:GetGameManager()
  if not GameManager then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnJokerClicked GameManager is nil")
    return
  end
  local JokerTipDesc = JokerCard:GetJokerTipDesc(GameManager)
  local TipsLen = #JokerTipDesc
  if TipsLen > 0 then
    if TipsLen > 1 then
      Widget.Bubble_Card.Current:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Bubble_Card.Current_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Bubble_Card.Text_Current_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerTipDesc[1].key))
      Widget.Bubble_Card.Text_Current_Num:SetText(JokerTipDesc[1].value)
      Widget.Bubble_Card.Text_Current_Tips_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerTipDesc[2].key))
      Widget.Bubble_Card.Text_Current_Num_1:SetText(JokerTipDesc[2].value)
    else
      Widget.Bubble_Card.Current:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Bubble_Card.Current_1:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Bubble_Card.Text_Current_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerTipDesc[1].key))
      Widget.Bubble_Card.Text_Current_Num:SetText(JokerTipDesc[1].value)
    end
  else
    Widget.Bubble_Card.Current:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Card.Current_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local JokerConfig = JokerCard.Config
  local JokerDesc = JokerConfig.DescID or 1691000012
  local JokerDescParams = JokerCard:GetJokerDescParams(self.GameController and self.GameController.GameManager or nil)
  local Params = table.unpack(JokerDescParams)
  local JokerDescText = _SP.MultiLanguageManager:GetLanguageTransData(JokerDesc)
  if Params then
    JokerDescText = _SP.LocalizeUtil.FormatText(JokerDescText, table.unpack(JokerDescParams))
  end
  Widget.Bubble_Card.Text_Description:SetText(JokerDescText)
end

function UMG_Balatro_Joker_CardSlot:OnJokerSellClicked(DelegateID, Index, Widget)
  local JokerCard = self.JokerList[Index]
  if not JokerCard then
    _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnJokerSellClicked JokerCard is nil")
    return
  end
  if JokerCard.IsEternal then
    self.Popup:ShowToastWidgetByID(1690000058)
    return
  end
  self.SoldIndex = Index
  local isSellSuccess = self.LogicDriver:Req_BalatroSellJoker(_SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker, JokerCard.JokerID)
  if not isSellSuccess then
    _SP.Logger.LogWarn("UMG_Balatro_Joker_CardSlot:OnJokerSellClicked SellJoker failed")
    return
  end
end

function UMG_Balatro_Joker_CardSlot:OnJokerLinkClicked(DelegateID, HyperLinkContent, Widget)
  self:OnJokerLinkClickedClose()
  if self.OwnerWidget and self.OwnerWidget.Tarot_CardSlot and Widget then
    _SP.UIManager:AddSelfFocusObserverView(Widget.Bubble_Card.Text_Description, self.OwnerWidget.Tarot_CardSlot)
  end
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local AnnotationConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Annotation, AnnotationId)
    if AnnotationConfig then
      if not AnnotationConfig.Desc then
        _SP.Logger.LogError("UMG_Balatro_Joker_CardSlot:OnJokerLinkClicked AnnotationConfig.Desc is nil")
        return
      end
      local DescValue = AnnotationConfig.DescValue
      local contentText = ""
      if DescValue then
        contentText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(AnnotationConfig.Desc), table.unpack(DescValue))
      else
        contentText = _SP.MultiLanguageManager:TryGetLocalizedText(AnnotationConfig.Desc)
      end
      local displayData = {
        ShowStyle = 0,
        ItemInfo = nil,
        MainTitle = _SP.MultiLanguageManager:TryGetLocalizedText(AnnotationConfig.Name),
        SubTitle = "",
        Content = _SP.MultiLanguageManager:TryGetLocalizedText(AnnotationConfig.Desc)
      }
      local InOtherConfig = {
        PassthroughInputType = _SP.DataManager.DataEnumTypeConfig.PassthroughInputType.Passthrough,
        DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.CenteredBelow
      }
      local tipsModule = self.ParentSubModule:GetOtherSubModule("GlobalFloatingPrompt")
      if tipsModule and Widget and Widget.Bubble_Card and Widget.Bubble_Card.Text_Description then
        self.bJokerLinkTipsOpen = true
        tipsModule:ShowFloatingDescTip(Widget.Bubble_Card.Text_Description, displayData, InOtherConfig)
      end
    end
  end
end

function UMG_Balatro_Joker_CardSlot:OnJokerLinkClickedClose()
  local FloatingPrompt = self.ParentSubModule:GetOtherSubModule("GlobalFloatingPrompt")
  if FloatingPrompt then
    FloatingPrompt:CloseFloatingWindow()
  end
  self.bJokerLinkTipsOpen = false
end

function UMG_Balatro_Joker_CardSlot:OnCancelJokerClick(isUseTarot)
  if self.JokerCardTable == nil or 0 == #self.JokerCardTable then
    return
  end
  for i, v in ipairs(self.JokerCardTable) do
    if v and v.EntryWidget then
      local Widget = v.EntryWidget
      if Widget and Widget.Bubble_Card then
        if Widget.Bubble_Card.Btn_Sell then
          Widget.Bubble_Card.Btn_Sell:WBPSetDisableNotHit(isUseTarot)
        end
        local JokerCard = self.JokerList[i]
        if JokerCard and JokerCard.IsEternal then
          Widget.Bubble_Card.Btn_Sell:WBPSetDisableNotHit(true)
        end
      end
    end
  end
end

function UMG_Balatro_Joker_CardSlot:OnHideJoker()
  if self.JokerCardTable == nil or 0 == #self.JokerCardTable or not self.CurJokerIndex then
    return
  end
  if self.isHideJoker then
    return
  end
  local Widget = self.JokerCardTable[self.CurJokerIndex] and self.JokerCardTable[self.CurJokerIndex].EntryWidget or nil
  if Widget and Widget.Bubble_Card then
    local EndTime = Widget.Select:GetEndTime()
    Widget:PlayAnimationReverse(Widget.Select, EndTime)
    Widget.Bubble_Card:PlayAnimation(Widget.Bubble_Card.Common_Out)
    Widget.Bubble_Card.Root:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.CurJokerIndex = nil
  self.isHideJoker = true
  self.ParentSubModule:OnSetShopClickVisibility(not self.isHideJoker)
end

function UMG_Balatro_Joker_CardSlot:OnInputDeviceChanged(InputDeviceType)
  self.isUseNavigation = 2 == InputDeviceType
  if self.JokerCardTable == nil or 0 == #self.JokerCardTable then
    return
  end
  local isShowInput = self.isUseNavigation and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  for i = 1, #self.JokerCardTable do
    if self.JokerCardTable[i] and self.JokerCardTable[i].EntryWidget then
      self.JokerCardTable[i].EntryWidget.Bubble_Card.Btn_Sell.UMG_InputPrompt:SetVisibility(isShowInput)
    end
  end
  self:OnJokerLinkClickedClose()
end

function UMG_Balatro_Joker_CardSlot:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BindJokerClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindJokerClicked = {}
  for _, v in pairs(self.BindJokerSellClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindJokerSellClicked = {}
  for _, v in pairs(self.BindLinkClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
  end
  self.BindLinkClicked = {}
  if self.BindJokerDragStart then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindJokerDragStart)
    self.BindJokerDragStart = nil
  end
  if self.BindJokerDragOver then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindJokerDragOver)
    self.BindJokerDragOver = nil
  end
  if self.BindPlaySellAnim then
    self.ParentSubModule:UnRegisterPlaySellAnimationDelegate(self.BindPlaySellAnim)
    self.BindPlaySellAnim = nil
  end
  if self.BindUpdateCards then
    self.ParentSubModule:UnRegisterUpdateCardsDelegate(self.BindUpdateCards)
    self.BindUpdateCards = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  for k, Widget in ipairs(self.JokerCardTable) do
    self.ParentSubModule:SetCurJokerWidgets(k, nil)
  end
  self.JokerCardTable = nil
  self.Widget.CardPanel_Joker:ClearItems()
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
end

return UMG_Balatro_Joker_CardSlot
