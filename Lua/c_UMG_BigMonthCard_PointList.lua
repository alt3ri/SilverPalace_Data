local c_UMG_BigMonthCard_PointList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_BigMonthCard_PointList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.UISystem = self:GetSubModuleSystem("System")
end

function c_UMG_BigMonthCard_PointList:OnUnInitialize()
end

function c_UMG_BigMonthCard_PointList:OnShow()
  if self.UISystem then
    local PreviewMotiveIDList = self.UISystem:GetPreviewMotiveIDList()
    self.WidgetBP.UniFallView_Point:BP_SetListItems(_SP.SPUtil.CountTableNum(PreviewMotiveIDList))
  end
end

function c_UMG_BigMonthCard_PointList:OnHidden()
end

function c_UMG_BigMonthCard_PointList:BindEvent_UniFallView_Point_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_PointList:BindEvent_UniFallView_Point_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
end

return c_UMG_BigMonthCard_PointList
