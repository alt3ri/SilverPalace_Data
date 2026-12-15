local s_CSM_GCL_GMCommand = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GCL_GMCommand:OnConstruct(waitingList)
  self.GM_Category = "GuideUnitTest"
end

function s_CSM_GCL_GMCommand:OnInitialize(waitingList)
  self:GMAddDebugPanel()
end

function s_CSM_GCL_GMCommand:OnUnInitialize()
end

function s_CSM_GCL_GMCommand:GMAddDebugPanel()
  local start_guide_str = "\229\188\128\229\167\139\229\188\149\229\175\188(\230\184\133\229\141\149)"
  local stop_guide_str = "\231\187\147\230\157\159\229\188\149\229\175\188(\230\184\133\229\141\149)"
  local randominput_guide_str = "\233\154\143\230\156\186\229\174\140\230\136\144\228\184\128\230\172\161\229\188\149\229\175\188"
end

function s_CSM_GCL_GMCommand:EnableRandomTrigger_CL()
  self.ParentSubModule.SubSystems.CheckListSystem:_Gm_RandomTrigger()
end

function s_CSM_GCL_GMCommand:StartGuide_CL(Param1, _)
  local guide_id_arr = _SP.SPUtil.split(Param1, ",")
  for _, guide_id in ipairs(guide_id_arr) do
    self.ParentSubModule:StartGuide(tonumber(guide_id))
  end
end

function s_CSM_GCL_GMCommand:StopGuide_CL()
  self.ParentSubModule:EndGuide()
end

return s_CSM_GCL_GMCommand
