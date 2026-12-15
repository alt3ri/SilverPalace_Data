local SM_Common_Balatro = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Balatro.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Balatro/SMC_Common_Balatro"):New()
SM_Common_Balatro.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Balatro/SL_Common_Balatro"):New()

function SM_Common_Balatro:OnConstruct(MainModuleConfig)
end

function SM_Common_Balatro:OnInitialize(MainModuleConfig)
  self.SystemFunctionHandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.Balatro
  })
  self.DataSystem = self:GetSubModuleSystem("Data")
  self:LoadFromExcel()
  self:_InitSnapshotProtoc()
  self.bStepEnableInput = true
  self.bIsShowPauseUI = false
  self.DisableInputTag = {}
end

function SM_Common_Balatro:OnUnInitialize()
  if self.DisableInputTag then
    for tag, value in pairs(self.DisableInputTag) do
      if value then
        _SP.UIManager:EnableInput(string.format("Balatro.%s", tag))
      end
    end
  end
  self.SystemFunctionHandleProxy = nil
  self.DisableInputTag = nil
end

function SM_Common_Balatro:OnSystemFunctionActive(Params, SystemFunctionType)
  if self.SystemFunctionHandleProxy then
    self.SystemFunctionHandleProxy:OnSystemFunctionActiveFinish()
    self.bIsShowPauseUI = false
  end
end

function SM_Common_Balatro:SetIsShowPauseUI(IsShowPauseUI)
  self.bIsShowPauseUI = IsShowPauseUI
end

function SM_Common_Balatro:GetIsShowPauseUI()
  return self.bIsShowPauseUI or not self:GetEnableBalatroUIInput()
end

function SM_Common_Balatro:NeedAutoTickSystem()
  return true
end

function SM_Common_Balatro:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.SystemFunctionHandleProxy then
    self.SystemFunctionHandleProxy:OnSystemFunctionDeActiveFinish()
  end
end

function SM_Common_Balatro:LoadFromExcel()
  self.Config = self
  self:_LoadGameConstants()
  self:_LoadPokerBuff()
  self:_LoadHandsTable()
end

function SM_Common_Balatro:_InitSnapshotProtoc()
  local protoc = _SP.protobuf.new()
  local SM_Balatro_ClientProto = require("Module/CommonSubModule/SubModule_Balatro/SM_Balatro_ClientProto")
  
  function protoc.unknown_import(_, name)
    _SP.Logger.LogWarn("Balatro Snapshot protoc: unknown_import %s", name)
    return false
  end
  
  function protoc.unknown_type(_, name)
    _SP.Logger.LogWarn("Balatro Snapshot protoc: unknown_type %s", name)
    return false
  end
  
  protoc:load(SM_Balatro_ClientProto.SnapshotProtoSchema)
end

function SM_Common_Balatro:_LoadGameConstants()
  local constTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroConst)
  if not constTable then
    return
  end
  for _, row in pairs(constTable) do
    if row.Key and row.Key ~= "" then
      local tonumber_val = tonumber(row.Value)
      self.SubModuleConfig.GameConstants[row.Key] = tonumber_val or row.Value
    end
  end
end

function SM_Common_Balatro:_LoadPokerBuff()
  local EBalatroPorkerBuff = _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff
  local buffTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroPokerBuffTable)
  if not buffTable then
    return
  end
  for _, row in pairs(buffTable) do
    local param1 = row.Param and row.Param[1]
    if param1 then
      local val = tonumber(param1)
      if row.Type == EBalatroPorkerBuff.MultCard then
        self.SubModuleConfig.GameConstants.MultCardBonus = val
      elseif row.Type == EBalatroPorkerBuff.BonusCard then
        self.SubModuleConfig.GameConstants.BonusCardChips = val
      elseif row.Type == EBalatroPorkerBuff.GlassCard then
        self.SubModuleConfig.GameConstants.GlassCardMultiplier = val
      elseif row.Type == EBalatroPorkerBuff.SteelCard then
        self.SubModuleConfig.GameConstants.SteelCardMultiplier = val
      elseif row.Type == EBalatroPorkerBuff.StoneCard then
        self.SubModuleConfig.GameConstants.StoneCardChips = val
      elseif row.Type == EBalatroPorkerBuff.GoldCard then
        self.SubModuleConfig.GameConstants.GoldCardMoney = val
      elseif row.Type == EBalatroPorkerBuff.LuckyCard and row.Param then
        local p1 = row.Param[1]
        if p1 then
          local chance, bonus = string.match(tostring(p1), "(%d+)=(%d+)")
          self.SubModuleConfig.GameConstants.LuckyCardMultChance = tonumber(chance) or 2000
          self.SubModuleConfig.GameConstants.LuckyCardMultBonus = tonumber(bonus) or 20
        end
        local p2 = row.Param[2]
        if p2 then
          local chance, bonus = string.match(tostring(p2), "(%d+)=(%d+)")
          self.SubModuleConfig.GameConstants.LuckyCardMoneyChance = tonumber(chance) or 700
          self.SubModuleConfig.GameConstants.LuckyCardMoneyBonus = tonumber(bonus) or 20
        end
      end
    end
  end
end

function SM_Common_Balatro:_LoadHandsTable()
  local HandsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  if not HandsTable then
    return
  end
  local handNameMap = {}
  for name, value in pairs(_SP.DataManager.DataEnumTypeConfig.EBalatroPorkerHand) do
    handNameMap[value] = name
  end
  for id, row in pairs(HandsTable) do
    if not row.TypeName or 0 == row.TypeName or row.TypeName == "" then
      row.TypeName = handNameMap[row.Type] or tostring(id)
    end
  end
  local count = 0
  for _ in pairs(HandsTable) do
    count = count + 1
  end
  self.SubModuleConfig.GameConstants.HandTypeCount = count
end

function SM_Common_Balatro:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
end

function SM_Common_Balatro:GetBalatroCurrentRoundID()
  local driver = self:GetLogicDriver()
  if not driver then
    return 0
  end
  return driver:GetCurrentRoundID() or 0
end

function SM_Common_Balatro:GetLogicDriver()
  return self:GetSubModuleSystem("LogicDriver")
end

function SM_Common_Balatro:GetHandCfgs(HandType)
  return self.DataSystem:GetHandCfgs(HandType)
end

function SM_Common_Balatro:SetCurTarotConfig(TarotConfig, Index)
  self.DataSystem:SetCurTarotConfig(TarotConfig, Index)
end

function SM_Common_Balatro:GetCurTarotIndex()
  return self.DataSystem:GetCurTarotIndex()
end

function SM_Common_Balatro:GetCurGameController()
  return self.DataSystem:GetCurGameController()
end

function SM_Common_Balatro:GetFlowAnimationScale()
  return self.DataSystem:GetFlowAnimationScale()
end

function SM_Common_Balatro:SetFlowAnimationScale(animScale)
  self.DataSystem:SetFlowAnimationScale(animScale)
end

function SM_Common_Balatro:GetJokerEditionPath(EBalatroJokerEdition, IsEternal)
  return self.DataSystem:GetJokerEditionPath(EBalatroJokerEdition, IsEternal)
end

function SM_Common_Balatro:GetShopItemConfig(ShopItemID, ShopItemType)
  return self.DataSystem:GetShopItemConfig(ShopItemID, ShopItemType)
end

function SM_Common_Balatro:GetGrowthValues(HandType)
  return self.DataSystem:GetGrowthValues(HandType)
end

function SM_Common_Balatro:GetJokerConfig(JokerID)
  return self.DataSystem:GetJokerConfig(JokerID)
end

function SM_Common_Balatro:GetTempTablePool()
  if self.TempTablePool == nil then
    self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("PlayerDetailData")
  end
  return self.TempTablePool
end

function SM_Common_Balatro:GetCharacterCommandAudioByID(ID, Command)
  return self.DataSystem:GetCharacterCommandAudioByID(ID, Command)
end

function SM_Common_Balatro:OnRunStart()
  self.DataSystem:OnRunStart()
end

function SM_Common_Balatro:BuildBusinessFlow(name)
  local flow = require("Util/BusinessUtil/BusinessFlow").New(name, self:GetTempTablePool())
  return flow
end

function SM_Common_Balatro:GetEnableBalatroUIInput()
  return self.bStepEnableInput
end

function SM_Common_Balatro:EnableBalatroUIInput(tag)
  self.bStepEnableInput = true
  _SP.Logger.LogFormat("SM_Common_Balatro:EnableBalatroUIInput tag: %s", tostring(tag))
  self.DisableInputTag[tag] = nil
  _SP.UIManager:EnableInput(string.format("Balatro.%s", tag))
end

function SM_Common_Balatro:DisableBalatroUIInput(tag)
  self.bStepEnableInput = false
  _SP.Logger.LogFormat("SM_Common_Balatro:DisableBalatroUIInput tag: %s", tostring(tag))
  self.DisableInputTag[tag] = true
  _SP.UIManager:DisableInput(string.format("Balatro.%s", tag))
end

function SM_Common_Balatro:CommonFlowStep_EnableInput(flow, step_name, action_name)
  self:EnableBalatroUIInput(flow.Name)
  flow:OnStepActionFinish(step_name, action_name)
end

function SM_Common_Balatro:CommonFlowStep_DisableInput(flow, step_name, action_name)
  self:DisableBalatroUIInput(flow.Name)
  flow:OnStepActionFinish(step_name, action_name)
end

function SM_Common_Balatro:ExecutePlaySellAnimation(CardType)
  self.DataSystem:ExecutePlaySellAnimation(CardType)
end

function SM_Common_Balatro:RegisterPlaySellAnimationDelegate(lua_object, callback)
  return self.DataSystem:RegisterPlaySellAnimationDelegate(lua_object, callback)
end

function SM_Common_Balatro:UnRegisterPlaySellAnimationDelegate(bind_id)
  self.DataSystem:UnRegisterPlaySellAnimationDelegate(bind_id)
end

function SM_Common_Balatro:RegisterUpdateCardsDelegate(lua_object, callback)
  return self.DataSystem:RegisterUpdateCardsDelegate(lua_object, callback)
end

function SM_Common_Balatro:UnRegisterUpdateCardsDelegate(bind_id)
  self.DataSystem:UnRegisterUpdateCardsDelegate(bind_id)
end

function SM_Common_Balatro:PlayCards(ChooseCards)
  self.DataSystem:PlayCards(ChooseCards)
end

function SM_Common_Balatro:DiscardCards(ChooseCards)
  self.DataSystem:DiscardCards(ChooseCards)
end

function SM_Common_Balatro:OnSetShopClickVisibility(ShopClickVisibility)
  self.DataSystem:OnSetShopClickVisibility(ShopClickVisibility)
end

function SM_Common_Balatro:BalatroUseItem(ChooseCardList)
  self.DataSystem:BalatroUseItem(ChooseCardList)
end

function SM_Common_Balatro:GetCardTypeValue(cardType)
  return self.DataSystem:GetCardTypeValue(cardType)
end

function SM_Common_Balatro:CreateLongPressBtns(controller)
  return self.DataSystem:CreateLongPressBtns(controller)
end

function SM_Common_Balatro:DestroyLongPressBtns(btn)
  self.DataSystem:DestroyLongPressBtns(btn)
end

function SM_Common_Balatro:OnGetConstCardPathBySuit(Suit)
  return self.DataSystem:OnGetConstCardPathBySuit(Suit)
end

function SM_Common_Balatro:OnGetConstStoneName()
  return self.DataSystem:OnGetConstStoneName()
end

function SM_Common_Balatro:OnGetConstJokerEffectName(type)
  return self.DataSystem:OnGetConstJokerEffectName(type)
end

function SM_Common_Balatro:OnGetConstPokerIconName(Type)
  return self.DataSystem:OnGetConstPokerIconName(Type)
end

function SM_Common_Balatro:OnGetConstEternalName()
  return self.DataSystem:OnGetConstEternalName()
end

function SM_Common_Balatro:GetCardBGMaterial(JokerEdition)
  return self.DataSystem:GetCardBGMaterial(JokerEdition)
end

function SM_Common_Balatro:GetHandCardIcon(Type, Index)
  return self.DataSystem:GetHandCardIcon(Type, Index)
end

function SM_Common_Balatro:GetCurrentRoundSegmentInfo()
  return self.DataSystem:GetCurrentRoundSegmentInfo()
end

function SM_Common_Balatro:SetCurJokerIDs(JokerIDs, bDragEnd)
  return self.DataSystem:SetCurJokerIDs(JokerIDs, bDragEnd)
end

function SM_Common_Balatro:SetCurJokerWidgets(Index, Widget)
  return self.DataSystem:SetCurJokerWidgets(Index, Widget)
end

function SM_Common_Balatro:GetCurJokerWidget(Index)
  return self.DataSystem:GetCurJokerWidget(Index)
end

function SM_Common_Balatro:GetHandLevelIconPath()
  return self.DataSystem:GetHandLevelIconPath()
end

function SM_Common_Balatro:GetMaxJokerSlots()
  return self.DataSystem:GetMaxJokerSlots()
end

function SM_Common_Balatro:HideTips(Str)
  return self.DataSystem:HideTips(Str)
end

function SM_Common_Balatro:GetCharacterIconByID(ID)
  return self.DataSystem:GetCharacterIconByID(ID)
end

function SM_Common_Balatro:OnDiscardOver()
  self.DataSystem:OnDiscardOver()
end

function SM_Common_Balatro:GetCurCharacterCardBackByID(ID)
  return self.DataSystem:GetCurCharacterCardBackByID(ID)
end

function SM_Common_Balatro:RegisterHideCardInfoDelegate(lua_object, callback, ...)
  return self.DataSystem:RegisterHideCardInfoDelegate(lua_object, callback, ...)
end

function SM_Common_Balatro:OnGetPokerBuffTable()
  return self.DataSystem:OnGetPokerBuffTable() or {}
end

function SM_Common_Balatro:GetHandLevel(handTypeEnum)
  return self.DataSystem:GetHandLevel(handTypeEnum)
end

function SM_Common_Balatro:GetPlanetIconName(planetType)
  return self.DataSystem:GetPlanetIconName(planetType)
end

function SM_Common_Balatro:UnRegisterHideCardInfoDelegate(bind_id)
  self.DataSystem:UnRegisterHideCardInfoDelegate(bind_id)
end

function SM_Common_Balatro:RegisterShopClickVisibilityDelegate(lua_object, callback, ...)
  return self.DataSystem:RegisterShopClickVisibilityDelegate(lua_object, callback, ...)
end

function SM_Common_Balatro:UnRegisterShopClickVisibilityDelegate(lua_object, callback, ...)
  return self.DataSystem:UnRegisterShopClickVisibilityDelegate(lua_object, callback, ...)
end

return SM_Common_Balatro
