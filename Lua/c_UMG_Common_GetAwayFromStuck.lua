local c_UMG_Common_GetAwayFromStuck = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_GetAwayFromStuck:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Away_Tips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Away_StopVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Away_WaitingVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Away_NumStr = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SysGetAwayFromStuck = self.ParentSubModule:GetSubModuleSystem("GetAwayFromStuckSystem")
  self.SysGetAwayFromStuck.Delegate_RefreshPercent:Bind(self, self.RefreshPercent)
  self.SysGetAwayFromStuck.Delegate_WaitingBreak:Bind(self, self.WaitingBreak)
  self.ProgressDynMat = self.WidgetBP.Image_Time_Progress:GetDynamicMaterial()
  self.ProgressRedDynMat = self.WidgetBP.Image_Time_Progress_Red:GetDynamicMaterial()
  self.Percent_VectorType = UE.FLinearColor(1, -0.1, 0, 0)
  self.CD_Num_Max = 5
end

function c_UMG_Common_GetAwayFromStuck:OnUnInitialize()
end

function c_UMG_Common_GetAwayFromStuck:OnShow()
  self.Cur_CD_TimeInt = self.CD_Num_Max
  self:SetWidgetLuaBindingValue("Away_StopVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Away_WaitingVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Away_NumStr", tostring(self.Cur_CD_TimeInt))
  self:SetWidgetLuaBindingLocalizedText("Away_Tips", 1000012143)
end

function c_UMG_Common_GetAwayFromStuck:OnHidden()
end

function c_UMG_Common_GetAwayFromStuck:RefreshPercent(CD_Time, IsStopState)
  local CD_Percent = CD_Time / self.CD_Num_Max
  if not IsStopState then
    self.Percent_VectorType.G = CD_Percent
    self.ProgressDynMat:SetVectorParameterValue("MaskProcess", self.Percent_VectorType)
  else
    self.ProgressRedDynMat:SetScalarParameterValue("Percent", CD_Percent)
    self:SetWidgetLuaBindingLocalizedText("Away_Tips", 1000012144)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Stop_Once)
  end
  local CD_TimeInt = math.floor(CD_Time)
  CD_TimeInt = self.CD_Num_Max - CD_TimeInt
  if self.Cur_CD_TimeInt ~= CD_TimeInt then
    self.Cur_CD_TimeInt = CD_TimeInt
    self:SetWidgetLuaBindingValue("Away_NumStr", tostring(self.Cur_CD_TimeInt))
    self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
    _SP.Logger.Log(string.format("c_UMG_Common_GetAwayFromStuck : RefreshPercent Set FlipNumber TargetValue:%d", self.Cur_CD_TimeInt))
  end
end

function c_UMG_Common_GetAwayFromStuck:WaitingBreak(CD_Time)
  self:SetWidgetLuaBindingValue("Away_StopVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Away_WaitingVisi", UE.ESlateVisibility.Collapsed)
  self:RefreshPercent(CD_Time, true)
end

return c_UMG_Common_GetAwayFromStuck
