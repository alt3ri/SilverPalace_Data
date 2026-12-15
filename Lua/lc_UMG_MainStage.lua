local lc_UMG_MainStage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function lc_UMG_MainStage:OnInitialize()
end

function lc_UMG_MainStage:OnUnInitialize()
end

function lc_UMG_MainStage:PlayCommonStateAnimation(AnimationName)
  if "Common_Loop" == AnimationName and (not self.CaseID or self.CaseID ~= self.ParentSubModule:GetCurrentCaseID()) then
    return
  end
  self.Super.Super.PlayCommonStateAnimation(self, AnimationName)
end

function lc_UMG_MainStage:OnShow()
end

function lc_UMG_MainStage:OnHidden()
end

function lc_UMG_MainStage:GetCaseID()
  return self.CaseID
end

function lc_UMG_MainStage:SetCaseID(CaseID)
  self.CaseID = CaseID
end

return lc_UMG_MainStage
