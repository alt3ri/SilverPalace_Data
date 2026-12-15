local s_CSM_UIC_GetCaseCule = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CARD_TYPE = {Clue = 1, Evidence = 2}

function s_CSM_UIC_GetCaseCule:OnConstruct(waitingList)
  self.ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  self.EvidenceCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseEvidenceUITable)
end

function s_CSM_UIC_GetCaseCule:OnInitialize(waitingList)
  if not _SP.ModuleManager.CurrentModule then
    _SP.Logger.LogError("s_CSM_UIC_GetCaseCule:OnInitialize _SP.ModuleManager.CurrentModule is nil")
    return
  end
  self.CaseModule = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  if self.CaseModule then
    self.CaseUISys = self.CaseModule:GetSubModuleSystem("CaseUI")
  end
end

function s_CSM_UIC_GetCaseCule:OnInitializeNetworkData(waitingList)
end

function s_CSM_UIC_GetCaseCule:OnActive()
  local CaseModule = self:GetOtherSubModule("CaseModule")
  if not CaseModule then
    return
  end
  self.CaseModule = CaseModule
  self.BindID_ClueUnlock = self.CaseModule.Delegate_ClueUnlock:Register(self, self.OnClueUnlock)
  self.BindID_EvidenceUnlock = self.CaseModule.Delegate_EvidenceUnlock:Register(self, self.OnEvidenceUnlock)
  self.CardList = {}
end

function s_CSM_UIC_GetCaseCule:OnClueUnlock(CaseID, ClueID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_UIC_GetCaseCule:OnClueUnlock CaseID : " .. CaseID .. " ClueID : " .. ClueID)
  local CardData = self.ClueCfgMap[ClueID]
  self:addCardList(CardData, CARD_TYPE.Clue)
end

function s_CSM_UIC_GetCaseCule:OnEvidenceUnlock(CaseID, EvidenceObj)
  _SP.Logger.LogWithGFrameNumber("s_CSM_UIC_GetCaseCule:OnEvidenceUnlock CaseID : " .. CaseID .. " EvidenceID : " .. EvidenceObj.EvidenceID)
  local CardData = self.EvidenceCfgMap[EvidenceObj.EvidenceID]
  self:addCardList(CardData, CARD_TYPE.Evidence)
end

function s_CSM_UIC_GetCaseCule:OnCoreTick(DeltaTime)
  if self.IsShowingCard and self.TimerDelay then
    self.TimerDelay:TickEvent(DeltaTime)
  end
end

function s_CSM_UIC_GetCaseCule:addCardList(CardData, CardType)
  local cardTable = {}
  cardTable.CardData = CardData
  cardTable.CardType = CardType
  table.insert(self.CardList, cardTable)
  self.CardList[#self.CardList + 1] = cardTable
  self:StartShowCard()
end

function s_CSM_UIC_GetCaseCule:StartShowCard()
  if 0 == #self.CardList then
    return
  end
  if self.IsShowingCard then
    return
  end
  self.IsShowingCard = true
  local card = self.CardList[1]
  table.remove(self.CardList, 1)
  self:ShowCard(card.CardData, card.CardType)
end

function s_CSM_UIC_GetCaseCule:ShowCard(CardData, CardType)
  if CardType == CARD_TYPE.Clue then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_GetClue")
    local UMG_GetClue = self.ParentSubModule:GetViewModel():GetWidgetBlueprintObject("UMG_GetClue")
    local imagePath = self.CaseUISys:GetClueCardImagePath(CardData.ID)
    self:_ReleaseCardTextureLoad()
    self.CardTextureLoadHandle = _SP.LoadManager:AsyncLoadAsset(imagePath, self, self.OnLoadTexture, {UMG_GetClue, "Image_Cule"}, "UIController")
    self.ParentSubModule:GetViewModel():SetWidgetLuaBindingLocalizedTextNoControllerID("ClueName", CardData.CardNameID)
    self.ParentSubModule:GetViewModel():SetWidgetLuaBindingLocalizedTextNoControllerID("CaseStaticText_0", 1755100021)
  elseif CardType == CARD_TYPE.Evidence then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_GetEvidence")
    local UMG_GetEvidence = self.ParentSubModule:GetViewModel():GetWidgetBlueprintObject("UMG_GetEvidence")
    if CardData.ImagePath then
      self:_ReleaseCardTextureLoad()
      self.CardTextureLoadHandle = _SP.LoadManager:AsyncLoadAsset(CardData.ImagePath, self, self.OnLoadTexture, {
        UMG_GetEvidence,
        "Image_Evidence"
      }, "UIController")
    end
    self.ParentSubModule:GetViewModel():SetWidgetLuaBindingLocalizedTextNoControllerID("EvidenceName", CardData.NameID)
    self.ParentSubModule:GetViewModel():SetWidgetLuaBindingLocalizedTextNoControllerID("EvidenceDesc", CardData.NameDesc)
    self.ParentSubModule:GetViewModel():SetWidgetLuaBindingLocalizedTextNoControllerID("CaseStaticText_1", 1101200025)
  end
  self.TimerDelay = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.TimerDelay:Bind(self, self.ShowCardEnd, CardType)
  self.TimerDelay:Start(false, 5)
end

function s_CSM_UIC_GetCaseCule:OnLoadTexture(Handle, Texture, Widget, WidgetName, ErrorCode)
  if self.CardTextureLoadHandle == Handle then
    self.CardTextureLoadHandle = nil
  end
  _SP.LoadManager:ReleaseLoadHandle(Handle)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("s_CSM_UIC_GetCaseCule:OnLoadTexture load failed, WidgetName=%s, ErrorCode=%s", tostring(WidgetName), tostring(ErrorCode))
    return
  end
  if nil == Texture then
    _SP.Logger.LogError("s_CSM_UIC_GetCaseCule:OnLoadTexture Texture is nil")
    return
  end
  local Image_Cule = Widget[WidgetName]
  Image_Cule:SetBrushFromTexture(Texture)
end

function s_CSM_UIC_GetCaseCule:_ReleaseCardTextureLoad()
  if self.CardTextureLoadHandle and self.CardTextureLoadHandle > 0 then
    _SP.LoadManager:ReleaseLoadHandle(self.CardTextureLoadHandle)
  end
  self.CardTextureLoadHandle = nil
end

function s_CSM_UIC_GetCaseCule:ShowCardEnd(CardType)
  if CardType == CARD_TYPE.Clue then
    self.ParentSubModule:GetViewModel():CloseWidget("UMG_GetClue")
  elseif CardType == CARD_TYPE.Evidence then
    self.ParentSubModule:GetViewModel():CloseWidget("UMG_GetEvidence")
  end
  self.IsShowingCard = false
  self:StartShowCard()
end

function s_CSM_UIC_GetCaseCule:OnClear(waitingList)
  self.CardList = {}
end

function s_CSM_UIC_GetCaseCule:OnUnInitialize()
  self:_ReleaseCardTextureLoad()
  if self.CaseModule then
    self.CaseModule.Delegate_ClueUnlock:UnRegister(self.BindID_ClueUnlock)
    self.CaseModule.Delegate_EvidenceUnlock:UnRegister(self.BindID_EvidenceUnlock)
  end
end

return s_CSM_UIC_GetCaseCule
