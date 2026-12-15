local c_UMG_Balatro_Shop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local JokerRareNames = {
  1690000033,
  1690000034,
  1690000035,
  1690000036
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

local function GetCleanNumStr(Num)
  if not Num then
    _SP.Logger.LogError("c_UMG_Balatro_Shop GetCleanNumStr Num is Invalid Pls Check")
    return
  end
  if 0 == Num % 1 then
    return tostring(math.floor(Num))
  else
    return tostring(Num)
  end
end

function c_UMG_Balatro_Shop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InteractionArea_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tarot_CardSlot_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tarot_CardSlot_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tarot_CardSlot_Ol_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tarot_CardSlot_Text_Full_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Joker_CardSlot_Ol_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_1_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Deck_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_1_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InteractionArea_Btn_ViewHand_Btn_ViewHand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ViewHand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InteractionArea_Btn_Quit_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Deck_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_Text_Full_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Click_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.Popup = self:GetOtherSubModule("Popup")
  self.BindJokerClicked = {}
  self.BindJokerSellClicked = {}
  self.BindTarotClicked = {}
  self.BindTarotUseClicked = {}
  self.BindTarotSellClicked = {}
  self.BindShopItemClicked = {}
  self.BindLinkClicked = {}
  self.BindShopItemBuyClicked = {}
  self.JokerList = {}
  self.TarotList = {}
end

function c_UMG_Balatro_Shop:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Balatro_Shop:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self.isShowShopAnimation = true
  self.WidgetBinding.Btn_Click_1_Visibility = UE.ESlateVisibility.Collapsed
  self.IsShowViewHand = false
  if not self.InteractionArea then
    self.InteractionArea = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.InteractionAreaClass).New(self.ParentSubModule, self.WidgetBP.InteractionArea, true)
  end
  if not self.JokerCard then
    self.JokerCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.JokerCardSlotClass).New(self.ParentSubModule, self.WidgetBP.Joker_CardSlot, self.WidgetBP)
  end
  if not self.TarotCard then
    self.TarotCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.TarotCardSlotClass).New(self.ParentSubModule, self.WidgetBP.Tarot_CardSlot)
  end
  if not self.ViewHand then
    self.ViewHand = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ViewHandClass).New(self.ParentSubModule, self.WidgetBP.ViewHand)
  end
  self.BindHideCardInfo = self.ParentSubModule:RegisterHideCardInfoDelegate(self, self.HideTips)
  self.BindShowClick = self.ParentSubModule:RegisterShopClickVisibilityDelegate(self, self.SetBtnVisibility)
  self.WidgetBinding.ViewHand_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingLocalizedText("Btn_1_Text_Info_Text", 1690000061)
  self:SetWidgetLuaBindingLocalizedText("Btn_2_Text_Info_Text", 1690000059)
  self:SetWidgetLuaBindingLocalizedText("Tarot_CardSlot_Text_Full_Text", 1690000051)
  self:SetWidgetLuaBindingLocalizedText("Joker_CardSlot_Text_Full_Text", 1690000051)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1690000026)
  self.ShopRefreshCost = self.ParentSubModule.SubModuleConfig.GameConstants.ShopRefreshCost or 0
  self.ShopRefreshCost = math.floor(self.ShopRefreshCost)
  self.ShopRefreshCostAdd = self.ParentSubModule.SubModuleConfig.GameConstants.ShopRefreshCostAdd or 0
  self.ShopRefreshCostAdd = math.floor(self.ShopRefreshCostAdd)
  self.WidgetBinding.Btn_1_Text_Currency_Text = GetCleanNumStr(self.ShopRefreshCost)
  self.WidgetBP.Tarot_CardSlot.CardPanel_TarotCard.DragWidgetName = "None"
  self:OnShowCommonUI()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingLocalizedText("InteractionArea_Btn_Quit_UMG_InputPrompt_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("InteractionArea_Btn_ViewHand_UMG_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Btn_1_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_2_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Deck_UMG_InputPrompt_WBPText", 1000001006)
end

function c_UMG_Balatro_Shop:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  self.WidgetBinding.ViewHand_Visibility = UE.ESlateVisibility.Collapsed
  if self.BindLanguageChanged then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.BindLanguageChanged)
    self.BindLanguageChanged = nil
  end
  if self.BindShopItemsFinished then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindShopItemsFinished)
    self.BindShopItemsFinished = nil
  end
  if self.InteractionArea then
    self.InteractionArea:OnDestroy()
    self.InteractionArea = nil
  end
  if self.JokerCard then
    self.JokerCard:OnDestroy()
    self.JokerCard = nil
  end
  if self.TarotCard then
    self.TarotCard:OnDestroy()
    self.TarotCard = nil
  end
  if self.ViewHand then
    self.ViewHand:OnDestroy()
    self.ViewHand = nil
  end
  if self.BindHideCardInfo then
    self.ParentSubModule:UnRegisterHideCardInfoDelegate(self.BindHideCardInfo)
    self.BindHideCardInfo = nil
  end
  if self.BindShowClick then
    self.ParentSubModule:UnRegisterShopClickVisibilityDelegate(self.BindShowClick)
    self.BindShowClick = nil
  end
  for _, v in pairs(self.BindJokerClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindJokerClicked = {}
  for _, v in pairs(self.BindTarotClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTarotClicked = {}
  for _, v in pairs(self.BindJokerSellClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindJokerSellClicked = {}
  for _, v in pairs(self.BindTarotUseClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTarotUseClicked = {}
  for _, v in pairs(self.BindTarotSellClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTarotSellClicked = {}
  if self.BindIniShopItems then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIniShopItems)
    self.BindIniShopItems = nil
  end
  for _, v in pairs(self.BindShopItemClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindShopItemClicked = {}
  for _, v in pairs(self.BindLinkClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindLinkClicked = {}
  for _, v in pairs(self.BindShopItemBuyClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindShopItemBuyClicked = {}
  if self.GameController then
    if self.BindJokerSlotsChanged then
      self.GameController.OnJokerSlotsChanged:UnRegister(self.BindJokerSlotsChanged)
      self.BindJokerSlotsChanged = nil
    end
    if self.BindTarotSlotsChanged then
      self.GameController.OnConsumablesChanged:UnRegister(self.BindTarotSlotsChanged)
      self.BindTarotSlotsChanged = nil
    end
    if self.BindMoneyChanged then
      self.GameController.OnMoneyChanged:UnRegister(self.BindMoneyChanged)
      self.BindMoneyChanged = nil
    end
    if self.BindShopItemsChanged then
      self.GameController.OnShopItemsChanged:UnRegister(self.BindShopItemsChanged)
      self.BindShopItemsChanged = nil
    end
    self.GameController = nil
  end
  if self.BindInitSuit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitSuit)
    self.BindInitSuit = nil
  end
  if self.BindInitNum then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitNum)
    self.BindInitNum = nil
  end
  self.ShopItems = {}
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  for i = 1, #self.ShopItems do
    local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if widget then
      widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.WidgetBP.UniFallView:ClearItems()
end

function c_UMG_Balatro_Shop:OnShowCommonUI()
  self.GameController = self.ParentSubModule:GetCurGameController()
  if not self.GameController then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:OnShowCommon GameController is nil")
    return
  end
  self.JokerFactory = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerFactory").New(self.GameController.LCGRandom, self.ParentSubModule.SubModuleConfig)
  local BlindState = self.GameController:GetBlindState()
  if not BlindState or BlindState ~= ProtoCommMacroEnum.EnmBalatroBlindStatus.BALATRO_BLIND_STATUS_SHOPPING then
    return
  end
  if self.BindJokerSlotsChanged then
    self.GameController.OnJokerSlotsChanged:UnRegister(self.BindJokerSlotsChanged)
    self.BindJokerSlotsChanged = nil
  end
  self.BindJokerSlotsChanged = self.GameController.OnJokerSlotsChanged:Register(self, self.OnShowJokerCards)
  if self.BindTarotSlotsChanged then
    self.GameController.OnConsumablesChanged:UnRegister(self.BindTarotSlotsChanged)
    self.BindTarotSlotsChanged = nil
  end
  self.BindTarotSlotsChanged = self.GameController.OnConsumablesChanged:Register(self, self.OnShowTarotCards)
  if self.BindMoneyChanged then
    self.GameController.OnMoneyChanged:UnRegister(self.BindMoneyChanged)
    self.BindMoneyChanged = nil
  end
  self.BindMoneyChanged = self.GameController.OnMoneyChanged:Register(self, self.OnShowMoney)
  if self.BindShopItemsChanged then
    self.GameController.OnShopItemsChanged:UnRegister(self.BindShopItemsChanged)
    self.BindShopItemsChanged = nil
  end
  self.BindShopItemsChanged = self.GameController.OnShopItemsChanged:Register(self, self.OnShowShopItems)
  local JokerCardList = self.GameController:GetJokerSlots()
  local TarotCardList = self.GameController:GetConsumableSlots()
  local ShopItems = self.GameController:GetShopItems()
  self:OnShowPortrait()
  self:OnShowShopItems(ShopItems)
  self:OnShowJokerCards(JokerCardList)
  self:OnShowTarotCards(TarotCardList)
  self.AllDeckCardNum = self.GameController:GetDeckCardCount() or 0
  self.AllDeckCardNum = math.floor(self.AllDeckCardNum)
  self:OnShowDeckCards()
  local CurPlayerID = self.GameController:GetCurPlayerID() or 1
  local CardBackPath = self.ParentSubModule:GetCurCharacterCardBackByID(CurPlayerID)
  if CardBackPath then
    self.IconLoader:LoadIcon(CardBackPath, self, self.LoadCardBack)
  end
end

function c_UMG_Balatro_Shop:SetBtnVisibility(isShow)
  self.WidgetBinding.Btn_Click_1_Visibility = isShow and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
end

function c_UMG_Balatro_Shop:OnShowPortrait()
  self:OnShowMoney()
end

function c_UMG_Balatro_Shop:OnShowMoney(MoneyData)
  if not self.InteractionArea then
    _SP.Logger.Log("c_UMG_Balatro_Run:OnShowMoney InteractionArea is nil")
    return
  end
  local CurMoneyData = {}
  if not MoneyData then
    CurMoneyData.currentMoney = self.GameController:GetMoney() or 0
    CurMoneyData.delta = 0
  else
    CurMoneyData.currentMoney = MoneyData.currentMoney or 0
    CurMoneyData.delta = MoneyData.delta or 0
  end
  self.CurMoney = math.floor(CurMoneyData.currentMoney)
  self.InteractionArea:OnShowMoney(CurMoneyData)
  self:OnRefreshCostMoney()
end

function c_UMG_Balatro_Shop:OnRefreshCostMoney()
  if self.CurMoney >= self.ShopRefreshCost then
    self.WidgetBinding.Btn_1_bDisable = false
    self.WidgetBinding.Btn_1_State = 0
  else
    self.WidgetBinding.Btn_1_bDisable = true
    self.WidgetBinding.Btn_1_State = 1
  end
  if not self.ShopItems or 0 == #self.ShopItems then
    return
  end
  for i = 1, #self.ShopItems do
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if not Widget then
      return
    end
    local ShopItem = self.ShopItems[i]
    if not ShopItem then
      Widget.SW_State:SetActiveWidgetIndex(1)
      Widget.EmptyPlaceHolder.TextBlock_NoItemTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010700012))
      _SP.Logger.Log("c_UMG_Balatro_Shop:OnInitShopItems ShopItem is nil")
      break
    end
    local IsSold = ShopItem.is_sold
    if IsSold then
      Widget.SW_State:SetActiveWidgetIndex(1)
      Widget.EmptyPlaceHolder.TextBlock_NoItemTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010700012))
    else
      local ShopItemConfig = self.ParentSubModule:GetShopItemConfig(ShopItem.item_id, ShopItem.item_type)
      if ShopItemConfig then
        local Price = ShopItemConfig.BuyPrice or 0
        if ShopItem.item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker then
          local lc_B_JokerBase = require("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
          Price = lc_B_JokerBase._PickPriceByEdition(ShopItemConfig.BuyPrice, ShopItem.edition or 1)
        end
        if Price <= self.CurMoney then
          Widget.Btn_Purchase.SW_State:SetActiveWidgetIndex(0)
          Widget.Btn_Purchase.Text_Currency_Able:SetText(Price)
          Widget.Btn_Purchase.Text_Info_Able:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000060))
        else
          Widget.Btn_Purchase.SW_State:SetActiveWidgetIndex(1)
          Widget.Btn_Purchase.Text_Currency_Disable:SetText(Price)
          Widget.Btn_Purchase.Text_Info_Disable:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000060))
        end
      end
    end
  end
end

function c_UMG_Balatro_Shop:OnShowShopItems(ShopItems)
  self.bDisabledNext = false
  if self.ShopItems and #self.ShopItems > 0 then
    local isSame = true
    for i = 1, #self.ShopItems do
      if not ShopItems[i] or not self.ShopItems[i] then
        isSame = false
        break
      end
      if self.ShopItems[i].is_sold ~= ShopItems[i].is_sold or self.ShopItems[i].item_id ~= ShopItems[i].item_id or self.ShopItems[i].item_type ~= ShopItems[i].item_type then
        isSame = false
      end
    end
    if isSame then
      return
    end
  end
  self.ShopItems = {}
  self.ShopRefreshCost = self.GameController:GetShopRefreshCount() * self.ShopRefreshCostAdd + self.ParentSubModule.SubModuleConfig.GameConstants.ShopRefreshCost
  self.WidgetBinding.Btn_1_Text_Currency_Text = GetCleanNumStr(self.ShopRefreshCost)
  for _, v in ipairs(ShopItems) do
    table.insert(self.ShopItems, v)
  end
  self.WidgetBinding.Btn_1_Text_Currency_Text = GetCleanNumStr(self.ShopRefreshCost)
  local CardLen = #self.ShopItems
  local CardLenLimit = self.GameController:GetHandLimit() or 8
  self.WidgetBinding.Text_HandCount_Text = CardLen .. "/" .. CardLenLimit
  if self.BindIniShopItems then
    self.WidgetBP.UniFallView:ResetAllItems()
    return
  end
  self.BindIniShopItems = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnInitShopItems)
  self.BindShopItemsFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView.BP_OnListInitFinished, self, self.OnShopItemsFinished)
  self.WidgetBP.UniFallView:BP_SetListItems(CardLen)
end

function c_UMG_Balatro_Shop:OnInitShopItems(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:OnInitShopItems Widget is nil")
    return
  end
  if Widget.NotPurchased then
    Widget.NotPurchased:SetRenderOpacity(1)
  end
  Index = Index + 1
  local ShopItem = self.ShopItems[Index]
  if not ShopItem then
    Widget.SW_State:SetActiveWidgetIndex(1)
    Widget.EmptyPlaceHolder.TextBlock_NoItemTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010700012))
    _SP.Logger.Log("c_UMG_Balatro_Shop:OnInitShopItems ShopItem is nil")
    return
  end
  local IsSold = ShopItem.is_sold
  if IsSold then
    Widget.SW_State:SetActiveWidgetIndex(1)
    Widget.EmptyPlaceHolder.TextBlock_NoItemTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010700012))
    return
  end
  local ShopItemConfig = self.ParentSubModule:GetShopItemConfig(ShopItem.item_id, ShopItem.item_type)
  if not ShopItemConfig then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:OnInitShopItems ShopItemConfig is nil")
    return
  end
  if self.isShowShopAnimation then
    Widget:PlayAnimation(Widget.Common_In)
  end
  local Price = ShopItemConfig.BuyPrice or 0
  if ShopItem.item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker then
    local lc_B_JokerBase = require("Module/CommonSubModule/SubModule_Balatro/Logics/Jokers/lc_B_JokerBase")
    Price = lc_B_JokerBase._PickPriceByEdition(ShopItemConfig.BuyPrice, ShopItem.edition or 1)
  end
  if Price <= self.CurMoney then
    Widget.Btn_Purchase.SW_State:SetActiveWidgetIndex(0)
    Widget.Btn_Purchase.Text_Currency_Able:SetText(Price)
    Widget.Btn_Purchase.Text_Info_Able:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000060))
  else
    Widget.Btn_Purchase.SW_State:SetActiveWidgetIndex(1)
    Widget.Btn_Purchase.Text_Currency_Disable:SetText(Price)
    Widget.Btn_Purchase.Text_Info_Disable:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000060))
  end
  if self.BindLinkClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindLinkClicked[Index])
    self.BindLinkClicked[Index] = nil
  end
  self.BindLinkClicked[Index] = _SP.DelegateEntry:RegisterCPPDelegate_String(Widget.Text_Explanation.OnHyperLinkClicked, self, self.OnShopItemLinkClicked, Widget)
  if Widget.Btn_ClickArea:IsPressed() then
  end
  if self.BindShopItemClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindShopItemClicked[Index])
    self.BindShopItemClicked[Index] = nil
  end
  self.BindShopItemClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnShopItemClicked, Index, Price, Widget)
  Widget.SW_State:SetActiveWidgetIndex(0)
  local IconPath = ShopItemConfig.DescImgPath
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.LoadShopItemIcon, Index, ShopItem.item_type)
  end
  local CardName = ShopItemConfig.CardName
  if CardName then
    Widget.Text_HandName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CardName))
  end
  local DescID = ShopItemConfig.DescID
  if not DescID then
    return
  end
  Widget.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Modifier_Foil:SetVisibility(UE.ESlateVisibility.Collapsed)
  if Widget.Focus and Widget.Focus.SetVisibility then
    Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if ShopItem.item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker then
    Widget.SW_Frame:SetActiveWidgetIndex(0)
    local JokerCard = self.JokerFactory:CreateJoker(ShopItem.item_id, ShopItem.edition)
    if not JokerCard then
      _SP.Logger.LogWarn("c_UMG_Balatro_Shop:OnShowShopItems JokerCard is nil item_id: " .. ShopItem.item_id)
      return
    end
    local JokerDescParams = JokerCard:GetJokerDescParams(self.GameController and self.GameController:GetGameManager() or nil)
    local Params = table.unpack(JokerDescParams)
    local JokerDescText = _SP.MultiLanguageManager:GetLanguageTransData(DescID)
    if Params then
      JokerDescText = _SP.LocalizeUtil.FormatText(JokerDescText, table.unpack(JokerDescParams))
    end
    Widget.Text_Explanation:SetText(JokerDescText)
    local ItemRare = ShopItemConfig.Quality
    if ItemRare then
      Widget.Tag_Rarity:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Tag_Rarity.Text_Rarity:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerRareNames[ItemRare]))
      local RareColorList = Widget.Tag_Rarity.BgColor:ToTable()
      local RareColor = RareColorList[ItemRare]
      if RareColor then
        Widget.Tag_Rarity.Img_Bg:SetColorAndOpacity(RareColor)
      end
    end
    Widget.Joker:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    local IsEternal = ShopItem.is_eternal
    local JokerEdition = ShopItem.edition or 0
    if IsEternal then
      Widget.Img_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Desc:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Modifier_Sticker.Text_Modifier:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1696000011))
      Widget.Modifier_Sticker.SW_Bg:SetActiveWidgetIndex(1)
      Widget.Text_Desc_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1696000012))
    else
      Widget.Desc:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if JokerEdition > 1 then
      local EditionNameText = self.ParentSubModule:OnGetConstJokerEffectName(JokerEdition - 1)
      Widget.Img_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Value:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Modifier_Foil:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Modifier_Foil.Text_Modifier:SetText(EditionNameText)
      local EditionValue, EditionText = self.ParentSubModule:GetCardTypeValue(JokerEdition)
      if not EditionValue or not EditionText then
        _SP.Logger.LogError("c_UMG_Balatro_Shop:OnInitJoker EditionValue or EditionText is nil JokerEdition:" .. JokerEdition)
        return
      end
      Widget.Text_Value_Tips:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(EditionText), EditionValue))
      Widget.Text_Value_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Modifier_Foil.SW_Bg:SetActiveWidgetIndex(0)
    else
      Widget.Value:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Modifier_Foil:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local JokerTipDesc = JokerCard:GetJokerTipDesc()
    local TipsLen = #JokerTipDesc
    if TipsLen > 0 then
      if TipsLen > 1 then
        Widget.Current:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Current_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Text_Current_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerTipDesc[1].key))
        Widget.Text_Current_Num:SetText(JokerTipDesc[1].value)
        Widget.Text_Current_Tips_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerTipDesc[2].key))
        Widget.Text_Current_Num_1:SetText(JokerTipDesc[2].value)
      else
        Widget.Current:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Current_1:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Text_Current_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(JokerTipDesc[1].key))
        Widget.Text_Current_Num:SetText(JokerTipDesc[1].value)
      end
    else
      Widget.Current:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Current_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if string.match(JokerDescText, "<hyperlink(.-)>(.-)</>") then
      _SP.UIManager:SetNavigationContextId(Widget, 1, false)
    else
      _SP.UIManager:SetNavigationContextId(Widget, 0, false)
    end
  elseif ShopItem.item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
    Widget.SW_Frame:SetActiveWidgetIndex(1)
    local TarotParam = ShopItemConfig.UseCount or 20
    local TarotDescText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(DescID), TarotParam)
    Widget.Text_Explanation:SetText(TarotDescText)
    Widget.Tag_Rarity:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Joker:SetVisibility(UE.ESlateVisibility.Collapsed)
    if string.match(TarotDescText, "<hyperlink(.-)>(.-)</>") then
      _SP.UIManager:SetNavigationContextId(Widget, 1, false)
    else
      _SP.UIManager:SetNavigationContextId(Widget, 0, false)
    end
  elseif ShopItem.item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Planet then
    Widget.SW_Frame:SetActiveWidgetIndex(2)
    local HandType = ShopItemConfig.TargetHandType
    local GrowthTable = {}
    for i = 1, #HandType do
      local GrowthScore, GrowthRate = self.ParentSubModule:GetGrowthValues(HandType[i])
      GrowthTable[#GrowthTable + 1] = GrowthScore
      GrowthTable[#GrowthTable + 1] = GrowthRate
    end
    local PlanetDescText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(DescID), table.unpack(GrowthTable))
    Widget.Text_Explanation:SetText(PlanetDescText)
    Widget.Tag_Rarity:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Joker:SetVisibility(UE.ESlateVisibility.Collapsed)
    if string.match(PlanetDescText, "<hyperlink(.-)>(.-)</>") then
      _SP.UIManager:SetNavigationContextId(Widget, 1, false)
    else
      _SP.UIManager:SetNavigationContextId(Widget, 0, false)
    end
  end
end

function c_UMG_Balatro_Shop:OnShopItemsFinished()
  self.isShowShopAnimation = false
end

function c_UMG_Balatro_Shop:OnShopItemLinkClicked(DelegateID, HyperLinkContent, Widget)
  if not Widget or not Widget.Text_Explanation then
    return
  end
  self:OnShopItemLinkClickedClose()
  _SP.UIManager:AddSelfFocusObserverView(Widget.Text_Explanation, self.WidgetBP.Btn_1, self.WidgetBP.Btn_2, self.WidgetBP.Joker_CardSlot, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.InteractionArea.Btn_Quit, self.WidgetBP.Deck)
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
      if tipsModule then
        tipsModule:ShowFloatingDescTip(Widget.Text_Explanation, displayData, InOtherConfig)
      end
    end
  end
end

function c_UMG_Balatro_Shop:OnShopItemLinkClickedClose()
  local FloatingPrompt = self.ParentSubModule:GetOtherSubModule("GlobalFloatingPrompt")
  if FloatingPrompt then
    FloatingPrompt:CloseFloatingWindow()
  end
end

function c_UMG_Balatro_Shop:LoadShopItemEditionIcon(Image, Index, TagName)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:LoadShopItemEditionIcon Image is nil")
    return
  end
  local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget[TagName]:SetBrushFromTexture(Image)
  end
end

function c_UMG_Balatro_Shop:OnShowJokerEdition(Widget, Index)
  if 1 == Index then
    Widget.Icon_Tag_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Icon_Tag_2:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Icon_Tag_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Icon_Tag_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Balatro_Shop:LoadShopItemIcon(Image, Index, item_type)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:LoadShopItemIcon Image is nil")
    return
  end
  local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    if item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker then
      Widget.Icon_Card_Joker:SetBrushFromTexture(Image)
    elseif item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
      Widget.Icon_Card_Tarot:SetBrushFromTexture(Image)
    elseif item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Planet then
      Widget.Icon_Card_Planet:SetBrushFromTexture(Image)
    end
  end
end

function c_UMG_Balatro_Shop:LoadShopItemBGMaterial(Image, Index)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:LoadShopItemIcon Image is nil")
    return
  end
  local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    Widget.Img_Card_Bg:SetBrushFromMaterial(Image)
  end
end

function c_UMG_Balatro_Shop:OnShopItemClicked(DelegateID, Index, Price, Widget)
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self:HideTips()
  if Price > self.CurMoney then
    return
  end
  local ShopItem = self.ShopItems[Index]
  if not ShopItem then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:OnShopItemClicked ShopItem is nil")
    return
  end
  local IsSold = ShopItem.is_sold
  if IsSold then
    return
  end
  local Len = 0
  if ShopItem.item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker then
    Len = #self.JokerList
    if Len >= self.GameController:GetMaxJokerSlots() then
      self.WidgetBinding.Joker_CardSlot_Ol_Hint_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBP.Joker_CardSlot:PlayAnimation(self.WidgetBP.Joker_CardSlot.Hint)
      return
    end
  elseif ShopItem.item_type == _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Tarot then
    Len = #self.TarotList
    if Len >= self.GameController:GetMaxConsumableSlots() then
      self.WidgetBinding.Tarot_CardSlot_Ol_Hint_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBP.Tarot_CardSlot:PlayAnimation(self.WidgetBP.Tarot_CardSlot.Hint)
      return
    end
  end
  local isSuccess = self.LogicDriver:Req_BalatroShopBuy(Index - 1)
  if not isSuccess then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:OnShopItemClicked Req_BalatroShopBuy failed")
  else
    if Widget.Focus and Widget.Focus.SetVisibility then
      Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.bDisabledNext = true
  end
end

function c_UMG_Balatro_Shop:OnShowJokerCards(JokerCardList)
  self.JokerList = JokerCardList
  if not self.JokerCard then
    _SP.Logger.Log("c_UMG_Balatro_Run:OnShowJokerCards JokerCard is nil")
    return
  end
  self.JokerCard:OnShowJokerCards(JokerCardList)
end

function c_UMG_Balatro_Shop:OnShowTarotCards(TarotCardList, PendingPlanets)
  if PendingPlanets and _SP.SPUtil.CountTableNum(PendingPlanets) > 0 then
    self.LogicDriver:Req_UsePendingPlanets(_SP.SPUtil.CountTableNum(PendingPlanets))
    return
  end
  self.TarotList = TarotCardList
  if not self.TarotCard then
    _SP.Logger.Log("c_UMG_Balatro_Run:OnShowTarotCards TarotCard is nil")
    return
  end
  self.TarotCard:OnShowTarotCards(TarotCardList, true)
end

function c_UMG_Balatro_Shop:HideTips(Str)
  if not self.JokerCard or not self.TarotCard then
    return
  end
  if not Str then
    self.JokerCard:OnHideJoker()
    self.TarotCard:OnHideTarot()
  elseif "TarotCard" == Str then
    self.JokerCard:OnHideJoker()
  elseif "JokerCard" == Str then
    self.TarotCard:OnHideTarot()
  end
  if self.ViewHand then
    self.ViewHand:SwitchVisibility(false)
  end
  self:SetBtnVisibility(false)
end

function c_UMG_Balatro_Shop:OnShowDeckCards()
  local DeckNum = self.GameController:GetDeckCardCount()
  if not DeckNum then
    _SP.Logger.LogWarn("c_UMG_Balatro_Shop:OnShowDeckCards DeckList is nil")
    return
  end
  DeckNum = math.floor(DeckNum)
  self.WidgetBinding.Deck_Text_Count_Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000079), DeckNum, self.AllDeckCardNum)
  self.DeckCards = self.GameController:GetDeckCards()
  self.ViewHand:OnShowViewHandCards()
end

function c_UMG_Balatro_Shop:LoadCardBack(Image)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Shop:LoadCardBack Image is nil")
    return
  end
  self.WidgetBP.Deck.Img_CardBack_Fx:SetBrushFromTexture(Image)
  self.WidgetBP.Deck.Img_CardBack_Fx_1:SetBrushFromTexture(Image)
  self.WidgetBP.Deck.Img_CardBack:SetBrushFromTexture(Image)
  self.WidgetBP.Deck.Img_Deck:SetBrushFromTexture(Image)
end

function c_UMG_Balatro_Shop:BindEvent_Btn_1_ButtonClickedEvent()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self:HideTips()
  if self.CurMoney < self.ShopRefreshCost then
    _SP.Logger.LogWarn("c_UMG_Balatro_Shop:BindEvent_Btn_1_ButtonClickedEvent Not enough money")
    return
  end
  local isRefreshSuccess = self.LogicDriver:Req_BalatroShopRefresh()
  if isRefreshSuccess then
    self.ShopRefreshCost = self.ShopRefreshCost + self.ShopRefreshCostAdd
    self.isShowShopAnimation = true
  else
    _SP.Logger.LogWarn("c_UMG_Balatro_Shop:BindEvent_Btn_1_ButtonClickedEvent RefreshShopItems failed")
  end
end

function c_UMG_Balatro_Shop:BindEvent_Btn_2_ButtonClickedEvent()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  if self.bDisabledNext then
    return
  end
  self.ParentSubModule:OnRunStart()
  self.ViewModel:CloseWidget("UMG_Balatro_Shop")
end

function c_UMG_Balatro_Shop:BindEvent_Deck_Btn_View_OnClicked()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self.JokerCard:OnHideJoker()
  self.TarotCard:OnHideTarot()
  self.ViewHand:SwitchVisibility()
  self.IsShowViewHand = not self.IsShowViewHand
  if self.IsShowViewHand then
    self.WidgetBinding.ViewHand_Visibility = UE.ESlateVisibility.HitTestInvisible
  end
  self:SetBtnVisibility(self.IsShowViewHand)
end

function c_UMG_Balatro_Shop:BindEvent_Btn_Click_OnClicked()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self:HideTips()
  if self.ViewHand then
    self.ViewHand:SwitchVisibility(false)
    self.IsShowViewHand = false
  end
end

function c_UMG_Balatro_Shop:BindEvent_Btn_Click_1_OnClicked()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self:HideTips()
  if self.ViewHand then
    self.ViewHand:SwitchVisibility(false)
    self.IsShowViewHand = false
  end
end

function c_UMG_Balatro_Shop:OnInputDeviceChanged(InputDeviceType)
  local E_GamePadIconVisi = 2 == InputDeviceType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local JokerPanel = self.WidgetBP.Joker_CardSlot.CardPanel_Joker
  for _, JokerItem in pairs(JokerPanel:GetListItems()) do
    local JokerWidget = JokerPanel:GetEntryWidgetFromItem(JokerItem)
    if JokerWidget then
      JokerWidget.Bubble_Card.Btn_Sell.UMG_InputPrompt:SetVisibility(E_GamePadIconVisi)
    end
  end
  local TarotPanel = self.WidgetBP.Tarot_CardSlot.CardPanel_TarotCard
  for _, TarotItem in pairs(TarotPanel:GetListItems()) do
    local TarotWidget = TarotPanel:GetEntryWidgetFromItem(TarotItem)
    if TarotWidget then
      TarotWidget.Bubble_Card.Btn_Sell.UMG_InputPrompt:SetVisibility(E_GamePadIconVisi)
      TarotWidget.Bubble_Card.Btn_Use.UMG_InputPrompt:SetVisibility(E_GamePadIconVisi)
    end
  end
  self:OnShopItemLinkClickedClose()
end

function c_UMG_Balatro_Shop:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if self.bDisabledNext then
      return
    end
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
      local BalatroCommon = self.ParentSubModule:GetOtherSubModule("BalatroCommon")
      if BalatroCommon then
        self.ParentSubModule:SetIsShowPauseUI(true)
        BalatroCommon:ShowPauseUI(self.WidgetName)
      end
      self.ViewModel:CloseWidget(self.WidgetName)
      return true
    end
  end
  return false
end

function c_UMG_Balatro_Shop:OnBalatroGuideActiveCondition(roundID)
  if not self.LogicDriver then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Discard
  end
  if not roundID or roundID <= 0 then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:OnGuideActiveCondition roundID is Invalid roundID: %s", tostring(roundID))
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Discard
  end
  local bCurrentRound = roundID == self.LogicDriver:GetCurrentRoundID()
  if not bCurrentRound then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Discard
  end
  local bEnableInput = self.ParentSubModule:GetEnableBalatroUIInput()
  if not bEnableInput then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Pending
  end
  return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Trigger
end

return c_UMG_Balatro_Shop
