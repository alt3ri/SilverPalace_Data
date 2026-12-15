local UMG_Balatro_ViewHand = {}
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

function UMG_Balatro_ViewHand:OnConstruct(ParentSubModule, Widget)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.GameController = self.ParentSubModule:GetCurGameController()
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_Balatro_ViewHand")
  self.isShow = false
  self.Widget.Text_Name:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000181)))
end

function UMG_Balatro_ViewHand:OnShowViewHandCards()
  local PokerSuitCount = self.ParentSubModule.SubModuleConfig.GameConstants.PokerSuitCount
  local PokerNumberCount = self.ParentSubModule.SubModuleConfig.GameConstants.PokerNumberCount
  self.PokerBuffTable = {}
  self.PokerBuffNumTable = {}
  self.PokerBuffTable = self.ParentSubModule:OnGetPokerBuffTable()
  if self.PokerBuffTable == nil or 0 == #self.PokerBuffTable then
    _SP.Logger.LogError("UMG_Balatro_ViewHand:OnShowViewHandCards PokerBuffTable is nil")
    return
  end
  self.PokerBuffNumTable = self.GameController:GetDeckCardsBuffCount() or {}
  local BuffNum = #self.PokerBuffTable
  local CurBuffNum = 0
  for _, v in pairs(self.PokerBuffNumTable) do
    CurBuffNum = CurBuffNum + v
  end
  self.Widget.Text_Num:SetText(CurBuffNum)
  local ColorList = self.Widget.Text_CountColor:ToTable()
  if ColorList then
    local Color = CurBuffNum > 0 and ColorList[1] or ColorList[2]
    self.Widget.Text_Num:SetColorAndOpacity(Color)
  end
  if self.BindInitSuit then
    self.Widget.UniFallView_TopStats:ResetAllItems()
    self.Widget.UniFallView_RankStats:ResetAllItems()
    self.Widget.UniFallView_Card:ResetAllItems()
    return
  end
  self.BindInitSuit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_TopStats.BP_OnEntryInitialized, self, self.OnInitSuit)
  self.Widget.UniFallView_TopStats:BP_SetListItems(PokerSuitCount + 1)
  self.BindInitNum = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_RankStats.BP_OnEntryInitialized, self, self.OnInitNum)
  self.Widget.UniFallView_RankStats:BP_SetListItems(PokerNumberCount)
  self.BindInitCard = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_Card.BP_OnEntryInitialized, self, self.OnInitCard)
  self.Widget.UniFallView_Card:BP_SetListItems(BuffNum)
end

function UMG_Balatro_ViewHand:OnInitSuit(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("UMG_Balatro_ViewHand:OnInitSuit Widget is nil")
    return
  end
  Index = Index + 1
  local ColorList = Widget.Text_CountColor:ToTable()
  if not ColorList then
    _SP.Logger.LogError("UMG_Balatro_ViewHand:OnInitSuit ColorList is nil")
    return
  end
  local CardSuit = self.ParentSubModule:OnGetConstPokerIconName(Index)
  if nil == CardSuit then
    Widget.SW_Type:SetActiveWidgetIndex(1)
    local Count = self.GameController:GetDeckHeadCount()
    Widget.Text_Count:SetText(Count)
    local Color = Count > 0 and ColorList[1] or ColorList[2]
    Widget.Text_Count:SetColorAndOpacity(Color)
    return
  end
  Widget.SW_Type:SetActiveWidgetIndex(0)
  Widget.Text_Type:SetText(tostring(CardSuit))
  local Count = self.GameController:GetDeckSuitCount(Index)
  Widget.Text_Count:SetText(Count)
  local Color = Count > 0 and ColorList[1] or ColorList[2]
  Widget.Text_Count:SetColorAndOpacity(Color)
end

function UMG_Balatro_ViewHand:OnInitNum(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("UMG_Balatro_ViewHand:OnInitNum Widget is nil")
    return
  end
  Index = Index + 1
  Widget.Text_Rank:SetText(CardRankStr[Index])
  local Count = self.GameController:GetDeckNumberCount(Index)
  Widget.Text_Count:SetText(Count)
  local ColorList = Widget.Text_CountColor:ToTable()
  if not ColorList then
    _SP.Logger.LogError("UMG_Balatro_ViewHand:OnInitSuit ColorList is nil")
    return
  end
  local Color = Count > 0 and ColorList[1] or ColorList[2]
  Widget.Text_Count:SetColorAndOpacity(Color)
end

function UMG_Balatro_ViewHand:OnInitCard(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("UMG_Balatro_ViewHand:OnInitCard Widget is nil")
    return
  end
  Index = Index + 1
  local BuffName = self.PokerBuffTable[Index].BuffName
  Widget.Text_Rank:SetText(BuffName)
  local CardCount = self.PokerBuffNumTable[self.PokerBuffTable[Index].BuffType] or 0
  Widget.Text_Count:SetText(CardCount)
  local ColorList = Widget.Text_CountColor:ToTable()
  if not ColorList then
    _SP.Logger.LogError("UMG_Balatro_ViewHand:OnInitSuit ColorList is nil")
    return
  end
  local Color = CardCount > 0 and ColorList[1] or ColorList[2]
  Widget.Text_Count:SetColorAndOpacity(Color)
end

function UMG_Balatro_ViewHand:SwitchVisibility(isShow)
  if false == isShow then
    if self.isShow == true then
      self.Widget:PlayAnimation(self.Widget.Common_Out)
      self.isShow = false
    end
    return
  end
  self.isShow = not self.isShow
  local Ani = self.isShow and self.Widget.Common_In or self.Widget.Common_Out
  self.Widget:PlayAnimation(Ani)
end

function UMG_Balatro_ViewHand:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindInitSuit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitSuit)
    self.BindInitSuit = nil
  end
  if self.BindInitNum then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitNum)
    self.BindInitNum = nil
  end
  if self.BindInitCard then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitCard)
    self.BindInitCard = nil
  end
  self.Widget = nil
  self.ParentSubModule = nil
end

return UMG_Balatro_ViewHand
