local s_CSM_GFP_FloatingWindowSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GFP_FloatingWindowSystem:OnConstruct(waitingList)
  self.FloatingWindowCloseDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_GFP_FloatingWindowSystem:OnInitialize(waitingList)
end

function s_CSM_GFP_FloatingWindowSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_GFP_FloatingWindowSystem:OnActive()
end

function s_CSM_GFP_FloatingWindowSystem:OnClear(waitingList)
  if self.ViewModel then
    self.ViewModel:CloseWidget("UMG_GFP_SuspensionPrompt")
  end
end

function s_CSM_GFP_FloatingWindowSystem:OnUnInitialize()
end

function s_CSM_GFP_FloatingWindowSystem:AddFloatingWindowToTarget(Target, InConfigID, OtherConfig, ...)
  local MenuAnchor = self.ViewModel:GetWidgetLuaObject("UMG_GFP_SuspensionPrompt")
  if not MenuAnchor or not Target then
    return nil
  end
  local Data = self:GetSuspensionConfigData(InConfigID)
  local ConfigData = {}
  _SP.CopyTable(Data, ConfigData)
  if OtherConfig then
    ConfigData.SubModuleName = OtherConfig.SubModuleName or ConfigData.SubModuleName
    ConfigData.UMGItemName = OtherConfig.UMGItemName or ConfigData.UMGItemName
    ConfigData.DisplayDirectionType = OtherConfig.DisplayDirectionType or ConfigData.DisplayDirectionType
    ConfigData.DisplayModeType = OtherConfig.DisplayModeType or ConfigData.DisplayModeType
    ConfigData.BorderStyleID = OtherConfig.BorderStyleID or ConfigData.BorderStyleID
    ConfigData.Offset = OtherConfig.Offset or ConfigData.Offset
    ConfigData.PassthroughInputType = OtherConfig.PassthroughInputType or ConfigData.PassthroughInputType or _SP.DataManager.DataEnumTypeConfig.PassthroughInputType.Consume
  end
  if not ConfigData then
    return nil
  end
  local BorderStyleData = self:GetBorderStyleData(ConfigData.BorderStyleID)
  return MenuAnchor:SetMenuAnchorData(Target, ConfigData, BorderStyleData, ...)
end

function s_CSM_GFP_FloatingWindowSystem:CloseFloatingWindow()
  local MenuAnchor = self.ViewModel:GetWidgetLuaObject("UMG_GFP_SuspensionPrompt")
  if not MenuAnchor then
    return
  end
  MenuAnchor:HideItem()
end

function s_CSM_GFP_FloatingWindowSystem:RegisterFloatingWindowCloseCallBack(LuaObject, CallBack)
  return self.FloatingWindowCloseDelegate:Register(LuaObject, CallBack)
end

function s_CSM_GFP_FloatingWindowSystem:UnRegisterFloatingWindowCloseCallBack(BindID)
  return self.FloatingWindowCloseDelegate:UnRegister(BindID)
end

function s_CSM_GFP_FloatingWindowSystem:BroadcastFloatingWindowClose()
  self.FloatingWindowCloseDelegate:Broadcast()
end

function s_CSM_GFP_FloatingWindowSystem:GetSuspensionConfigData(InConfigID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SuspensionConfigTable, InConfigID)
end

function s_CSM_GFP_FloatingWindowSystem:GetBorderStyleData(InBorderStyleID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BorderStyle, InBorderStyleID)
end

return s_CSM_GFP_FloatingWindowSystem
