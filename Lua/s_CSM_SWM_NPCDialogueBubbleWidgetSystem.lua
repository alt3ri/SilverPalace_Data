local s_CSM_SWM_NPCDialogueBubbleWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_NPCDialogueBubbleWidgetSystem:OnConstruct()
end

function s_CSM_SWM_NPCDialogueBubbleWidgetSystem:OnInitialize()
end

function s_CSM_SWM_NPCDialogueBubbleWidgetSystem:OnUnInitialize()
end

function s_CSM_SWM_NPCDialogueBubbleWidgetSystem:GetBubbleContentByWidgetCompID(WidgetCompID)
  local NPCMonsterModule = self:GetOtherSubModule("NPCMonster")
  if NPCMonsterModule then
    local ContentID = NPCMonsterModule:GetBubbleContentIDByWidgetCompID(WidgetCompID)
    if ContentID and ContentID > 0 then
      return ContentID
    end
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local NPCDialogueBubbleSystem = FunctionalNPCModule and FunctionalNPCModule:GetSubModuleSystem("NPCDialogueBubbleSystem")
  if NPCDialogueBubbleSystem then
    local ContentID = NPCDialogueBubbleSystem:GetBubbleContentByWidgetCompID(WidgetCompID)
    if ContentID and ContentID > 0 then
      return ContentID
    end
  end
  local AffinityAssistantModule = self:GetOtherSubModule("AffinityAssistant")
  local AssistantBubbleSystem = AffinityAssistantModule and AffinityAssistantModule:GetSubModuleSystem("AssistantDialogueBubbleSystem")
  if AssistantBubbleSystem then
    local ContentID = AssistantBubbleSystem:GetBubbleContentByWidgetCompID(WidgetCompID)
    if ContentID and ContentID > 0 then
      return ContentID
    end
  end
  local FollowAssistantModule = self:GetOtherSubModule("FollowAssistantModule")
  local FollowBubbleSystem = FollowAssistantModule and FollowAssistantModule:GetSubModuleSystem("FollowAssistantDialogueBubbleSystem")
  if FollowBubbleSystem then
    local ContentID = FollowBubbleSystem:GetBubbleContentByWidgetCompID(WidgetCompID)
    if ContentID and ContentID > 0 then
      return ContentID
    end
  end
  return 0
end

return s_CSM_SWM_NPCDialogueBubbleWidgetSystem
