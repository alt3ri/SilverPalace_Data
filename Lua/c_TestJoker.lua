local c_TestJoker = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_TestJoker:OnInitialize()
  self.RetBtnHandlers = {}
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Button_Space.OnClicked, self, self.OnSpaceBtnClicked)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnPhaseCompleted, self, self.OnPhaseCompleted)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnCardDragStarted, self, self.OnCardDragStarted)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnCardDragEnded, self, self.OnCardDragEnded)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CardPanel_Score.OnAddCompleted, self, self.OnAddCompleted)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CardPanel_Score.OnRemoveCompleted, self, self.OnRemoveCompleted)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.SpadeImagesHandleid = -1
  self.SpadeImages = {}
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Spade_2.T_Balatry_Spade_2", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Spade_3.T_Balatry_Spade_3", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Spade_4.T_Balatry_Spade_4", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Spade_5.T_Balatry_Spade_5", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Spade_6.T_Balatry_Spade_6", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Diamond_2.T_Balatry_Diamond_2", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Diamond_3.T_Balatry_Diamond_3", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Diamond_4.T_Balatry_Diamond_4", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Diamond_5.T_Balatry_Diamond_5", "testjoker")
  self.SpadeImagesHandleid, self.SpadeImages[#self.SpadeImages + 1] = _SP.LoadManager:SyncLoadAsset("/Game/UI/Common/Atlas/Sprites/CommonSubModule/Balatry/Icon_Poker/T_Balatry_Diamond_6.T_Balatry_Diamond_6", "testjoker")
  self.SendCardTable = self.WidgetBP.CardPanel_Send:SetListItems(self.WidgetBP.NewItems):ToTable()
  for i = 1, #self.SendCardTable do
    if self.SendCardTable[i].EntryWidget then
      self.SendCardTable[i].EntryWidget.Icon_Hand:SetBrushFromTexture(self.SpadeImages[i])
    end
  end
end

function c_TestJoker:OnUnInitialize()
end

function c_TestJoker:OnSpaceBtnClicked()
  local ComboboxValue = self.WidgetBP.ComboBoxString:GetSelectedOption()
  if "\229\143\145\231\137\140" == ComboboxValue then
    self.WidgetBP.CardPanel_Send:TransferItemsTo(self.SendCardTable, self.WidgetBP.CardPanel_Hand, UE.ECardPhase.Deal)
  elseif "\230\143\146\229\133\165\231\137\140" == ComboboxValue then
    self.SendCardTable = self.WidgetBP.CardPanel_Send:SetListItems(self.WidgetBP.NewItems):ToTable()
    for i = 1, #self.SendCardTable do
      if self.SendCardTable[i].EntryWidget then
        self.SendCardTable[i].EntryWidget.Icon_Hand:SetBrushFromTexture(self.SpadeImages[i])
      end
    end
    local NeedToAddTable = {
      self.SendCardTable[1],
      self.SendCardTable[4],
      self.SendCardTable[7],
      self.SendCardTable[10]
    }
    self.WidgetBP.CardPanel_Send:TransferItemsTo(NeedToAddTable, self.WidgetBP.CardPanel_Hand, UE.ECardPhase.Deal)
  elseif "\232\174\161\229\136\134" == ComboboxValue then
    local HandCardTable = self.WidgetBP.CardPanel_Hand:GetListItems():ToTable()
    local NeedToScore = {
      HandCardTable[1],
      HandCardTable[2],
      HandCardTable[3],
      HandCardTable[4]
    }
    self.WidgetBP.CardPanel_Hand:TransferItemsTo(NeedToScore, self.WidgetBP.CardPanel_Score, UE.ECardPhase.Play)
  elseif "\232\174\161\229\136\134\231\187\147\230\157\159" == ComboboxValue then
    local ScoreCardTable = self.WidgetBP.CardPanel_Score:GetListItems():ToTable()
    self.WidgetBP.CardPanel_Score:TransferItemsTo(ScoreCardTable, self.WidgetBP.CardPanel_ScoreDiscard, UE.ECardPhase.Discard)
  elseif "\230\140\137\232\138\177\232\137\178" == ComboboxValue then
    self.WidgetBP.CardPanel_Hand:SortCards(UE.ECardSortMode.BySuit)
  elseif "\230\140\137\229\164\167\229\176\143" == ComboboxValue then
    self.WidgetBP.CardPanel_Hand:SortCards(UE.ECardSortMode.ByRank)
  elseif "\229\188\131\231\137\140" == ComboboxValue then
    local HandCardTable = self.WidgetBP.CardPanel_Hand:GetListItems():ToTable()
    local NeedToDiscard = {
      HandCardTable[1],
      HandCardTable[2],
      HandCardTable[3],
      HandCardTable[4]
    }
    self.WidgetBP.CardPanel_Hand:TransferItemsTo(NeedToDiscard, self.WidgetBP.CardPanel_HandDiscard, UE.ECardPhase.Discard)
  elseif "Add" == ComboboxValue then
    local AddItems = {
      self.WidgetBP.NewItems[1],
      self.WidgetBP.NewItems[2]
    }
    local NewCardData = self.WidgetBP.CardPanel_Score:AddItemsAnimated(AddItems):ToTable()
    for i = 1, #NewCardData do
      NewCardData[i].EntryWidget.Icon_Hand:SetBrushFromTexture(self.SpadeImages[i])
    end
  elseif "Remove" == ComboboxValue then
    local ScoreCardTable = self.WidgetBP.CardPanel_Score:GetListItems():ToTable()
    local RemoveItems = {
      ScoreCardTable[#ScoreCardTable],
      ScoreCardTable[#ScoreCardTable - 1]
    }
    self.WidgetBP.CardPanel_Score:RemoveItemsAnimated(RemoveItems)
  end
end

function c_TestJoker:OnAddCompleted(DelID)
  _SP.Logger.Log("c_TestJoker : OnAddCompleted ")
end

function c_TestJoker:OnRemoveCompleted(DelID)
  _SP.Logger.Log("c_TestJoker : OnRemoveCompleted ")
end

function c_TestJoker:OnPhaseCompleted(DelID, CardPhase)
  if CardPhase == UE.ECardPhase.Deal then
  elseif CardPhase == UE.ECardPhase.Play then
  elseif CardPhase == UE.ECardPhase.Discard then
  end
end

function c_TestJoker:OnCardDragStarted(DelID, ID)
  _SP.Logger.Log("c_TestJoker : Dragstart " .. ID)
end

function c_TestJoker:OnCardDragEnded(DelID, ID)
  _SP.Logger.Log("c_TestJoker : DragEnd " .. ID)
end

function c_TestJoker:OnScoreDiscardBtnClicked()
  local DiscardCards = self.WidgetBP.CardPanel_Score:GetListItems():ToTable()
  self.WidgetBP.CardPanel_Score:TransferItemsTo(DiscardCards, self.WidgetBP.CardPanel_ScoreDiscard, UE.ECardPhase.Discard)
end

function c_TestJoker:OnShow()
end

function c_TestJoker:OnHidden()
end

function c_TestJoker:OnCoreTick(DeltaTime)
end

return c_TestJoker
