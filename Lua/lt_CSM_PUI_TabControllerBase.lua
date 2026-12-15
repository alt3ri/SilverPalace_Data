local lt_CSM_PUI_TabControllerBase = {}

function lt_CSM_PUI_TabControllerBase:SetTabInfoList(InTabInfoList)
  self.TabInfoList = InTabInfoList or {}
  self:UpdateTab()
end

function lt_CSM_PUI_TabControllerBase:Release()
  self.ParentSystem:ClearControllerByID(self.ID)
end

function lt_CSM_PUI_TabControllerBase:SelectTab(TabName)
end

function lt_CSM_PUI_TabControllerBase:GetSelectTabName()
  return self.CurSelectTabName
end

function lt_CSM_PUI_TabControllerBase:NextTab()
  if self.CurSelectTabName then
    local index = self:GetIndexByTabName(self.CurSelectTabName)
    if not index then
      return
    end
    index = math.min(index + 1, #self.TabInfoList)
    self:SelectTab(self.TabInfoList[index].TabName)
  end
end

function lt_CSM_PUI_TabControllerBase:PrevTab()
  if self.CurSelectTabName then
    local index = self:GetIndexByTabName(self.CurSelectTabName)
    if not index then
      return
    end
    index = math.max(index - 1, 1)
    self:SelectTab(self.TabInfoList[index].TabName)
  end
end

function lt_CSM_PUI_TabControllerBase:BindEventOnTabSelected(LuaObject, CallBack)
  self.OnTabSelected:Bind(LuaObject, CallBack)
end

function lt_CSM_PUI_TabControllerBase:UnBindEventOnTabSelected()
  self.OnTabSelected:UnBind()
end

function lt_CSM_PUI_TabControllerBase:OnConstruct_Extend(...)
end

function lt_CSM_PUI_TabControllerBase:OnDestruct_Extend()
end

function lt_CSM_PUI_TabControllerBase:UpdateTab()
end

function lt_CSM_PUI_TabControllerBase:OnInputDeviceChanged(InputDeviceType)
end

function lt_CSM_PUI_TabControllerBase:OnConstruct(WidgetBP, ID, ParentSystem, PoolHandle, ...)
  self.WidgetBP = WidgetBP
  self.PoolHandle = PoolHandle
  self.ID = ID
  self.ParentSystem = ParentSystem
  self.TabInfoList = {}
  self.CurSelectTabName = nil
  self.OnTabSelected = _SP.DeclarationUtil.LuaDelegate()
  self:OnConstruct_Extend(...)
end

function lt_CSM_PUI_TabControllerBase:OnDestruct()
  self:OnDestruct_Extend()
  self.OnTabSelected:UnBind()
  if self.PoolHandle and self.WidgetBP then
    self.PoolHandle:Push(self.WidgetBP)
  end
  self.PoolHandle = nil
  self.WidgetBP = nil
end

function lt_CSM_PUI_TabControllerBase:GetIndexByTabName(TabName)
  for index, TabInfo in ipairs(self.TabInfoList) do
    if TabInfo.TabName == TabName then
      return index
    end
  end
  return nil
end

return lt_CSM_PUI_TabControllerBase
