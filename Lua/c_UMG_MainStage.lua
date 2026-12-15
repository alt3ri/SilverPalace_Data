local c_UMG_MainStage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainStage:OnInitialize()
end

function c_UMG_MainStage:OnUnInitialize()
end

function c_UMG_MainStage:PlayCommonStateAnimation(AnimationName)
  if "Common_Loop" == AnimationName and (not self.CaseID or self.CaseID ~= self.ParentSubModule:GetCurrentCaseID()) then
    return
  end
  self.Super.Super.PlayCommonStateAnimation(self, AnimationName)
end

function c_UMG_MainStage:OnShow()
  if not self.CaseID or self.CaseID == 1001 then
  elseif self.CaseID == 1002 then
  elseif self.CaseID == 1003 then
  elseif self.CaseID == 2001 then
  end
end

function c_UMG_MainStage:OnHidden()
end

function c_UMG_MainStage:GetCaseID()
  return self.CaseID
end

function c_UMG_MainStage:SetCaseID(CaseID)
  self.CaseID = CaseID
end

return c_UMG_MainStage
