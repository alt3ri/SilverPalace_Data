local s_SB_ABW_ElementState = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_SB_ABW_ElementState:OnConstruct(waitingList)
end

function s_SB_ABW_ElementState:OnInitialize(waitingList)
  self.OnElementStateUpdate = _SP.DeclarationUtil.LuaDelegate()
  self.AshleyStage1SubType = _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.AshleyStage1
end

function s_SB_ABW_ElementState:OnActive()
end

function s_SB_ABW_ElementState:OnClear(waitingList)
end

function s_SB_ABW_ElementState:OnCoreTick()
  local Battlefield_ashleyboss = self.ParentSubModule:GetOtherSubModule("BattleFieldModule"):GetCurrentBattleField()
  if Battlefield_ashleyboss and Battlefield_ashleyboss.BattleFieldSubType ~= self.AshleyStage1SubType then
    return
  end
  if Battlefield_ashleyboss and Battlefield_ashleyboss.GetElementStateShowList then
    local ElementList = Battlefield_ashleyboss:GetElementStateShowList()
    local FinalStateEventList = Battlefield_ashleyboss:GetAllEnterFinalStateEvent()
    self.OnElementStateUpdate:ExecuteIfBind(ElementList, FinalStateEventList)
  end
end

function s_SB_ABW_ElementState:OnUnInitialize()
end

return s_SB_ABW_ElementState
