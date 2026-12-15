local c_UMG_BW_EOUI_MainPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_EOUI_MainPanel:StartObserve()
  self.ObserveBarrage_Lua:StartObserve()
  self.ObserveInfo_Lua:StartObserve()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_BW_EOUI_MainPanel:EndObserve()
  self.ObserveBarrage_Lua:EndObserve()
  self.ObserveInfo_Lua:EndObserve()
end

function c_UMG_BW_EOUI_MainPanel:OnExposeMonster()
  self.ObserveInfo_Lua:OnExposeMonster()
end

function c_UMG_BW_EOUI_MainPanel:Close()
  self.ObserveBarrage_Lua:Close()
  self.ObserveInfo_Lua:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BW_EOUI_MainPanel:OnProgressReachMax()
  self.ObserveInfo_Lua:OnProgressReachMax()
end

function c_UMG_BW_EOUI_MainPanel:ShowBarrageInfoList(BarrageInfoList, bIsLastTurn)
  self.ObserveBarrage_Lua:ShowBarrageInfoList(BarrageInfoList, bIsLastTurn)
end

function c_UMG_BW_EOUI_MainPanel:OnInitialize()
  self.MainSystem = self:GetSubModuleSystem("Main")
  self.ObserveBarrage_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BW_EOUI_ObserveBarrage")
  self.ObserveBarrage_BP = self.ViewModel:GetWidgetBlueprintObject("UMG_BW_EOUI_ObserveBarrage")
  self.ObserveInfo_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BW_EOUI_ObserveInfo")
  self.ObserveInfo_BP = self.ViewModel:GetWidgetBlueprintObject("UMG_BW_EOUI_ObserveInfo")
  self.WidgetBP.NamedSlot_ObserveInfo:AddChild(self.ObserveInfo_BP)
  self.WidgetBP.NamedSlot_ObserveBarrage:AddChild(self.ObserveBarrage_BP)
end

function c_UMG_BW_EOUI_MainPanel:OnUnInitialize()
end

function c_UMG_BW_EOUI_MainPanel:OnShow()
  self.ViewModel:OpenWidget("UMG_BW_EOUI_ObserveBarrage")
  self.ViewModel:OpenWidget("UMG_BW_EOUI_ObserveInfo")
end

function c_UMG_BW_EOUI_MainPanel:OnHidden()
  self.ViewModel:CloseWidget("UMG_BW_EOUI_ObserveBarrage")
  self.ViewModel:CloseWidget("UMG_BW_EOUI_ObserveInfo")
end

function c_UMG_BW_EOUI_MainPanel:Reset()
end

return c_UMG_BW_EOUI_MainPanel
