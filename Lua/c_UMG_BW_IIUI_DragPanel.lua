local c_UMG_BW_IIUI_DragPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_DragPanel:OnInitialize()
  self.BaseOffsetVector = UE.FVector2D(0, 0)
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.OneUIStateChangeHandle = self.InspectItemUISystem.OnUIStateChangeMultiDelegate:Register(self, self.OnUIStateChange)
  self.DelegateHandle_OnDrag = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnDrag, self, self.OnDrag)
  self.DelegateHandle_DragStart = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnStartExecute, self, self.OnDragStart)
  self.DelegateHandle_DragEnd = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface_Drag.OnEndExecute, self, self.OnDragEnd)
  self.bInDrag = false
  self.ViewPortSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  self.CaseInspectModule = self.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  self.DragRate = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CaseInspectConfig, "DragRate")) or 100
end

function c_UMG_BW_IIUI_DragPanel:OnUnInitialize()
  self.InspectItemUISystem.OnUIStateChangeMultiDelegate:UnRegister(self.OneUIStateChangeHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDrag)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_DragStart)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_DragEnd)
end

function c_UMG_BW_IIUI_DragPanel:OnShow()
end

function c_UMG_BW_IIUI_DragPanel:OnHidden()
end

function c_UMG_BW_IIUI_DragPanel:OnDrag(DelegateID, OffsetX, OffsetY, Type)
  OffsetX = OffsetX / self.ViewPortSize.X
  OffsetY = -OffsetY / self.ViewPortSize.Y
  self.BaseOffsetVector.X = OffsetX
  self.BaseOffsetVector.Y = OffsetY
  if 0 == Type then
    if self.CaseInspectModule then
      self.CaseInspectModule:AccumulateRotVect2D(self.BaseOffsetVector * self.DragRate)
    end
  elseif 2 == Type and self.CaseInspectModule then
    self.CaseInspectModule:SetRotVect2D(self.BaseOffsetVector * self.DragRate)
  end
end

function c_UMG_BW_IIUI_DragPanel:OnDragStart(DelegateID, OffsetX, OffsetY, Type)
  self.BaseOffsetVector.X = 0
  self.BaseOffsetVector.Y = 0
end

function c_UMG_BW_IIUI_DragPanel:OnDragEnd(DelegateID, OffsetX, OffsetY, Type)
  self.InspectItemUISystem:ShowUI()
end

function c_UMG_BW_IIUI_DragPanel:OnUIStateChange(UIState)
  if UIState == self.InspectItemUISystem.SubModuleConfig.CaseInspectState.InspectItem then
    self.ViewModel:OpenWidget(self.WidgetName)
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

return c_UMG_BW_IIUI_DragPanel
