local s_CSM_UIC_ChatEntry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_ChatEntry:OnConstruct(waitingList)
end

function s_CSM_UIC_ChatEntry:OnInitialize(waitingList)
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HUD_Chat,
    WidgetName = "UMG_Chat_Entry"
  })
end

function s_CSM_UIC_ChatEntry:OnInitializeNetworkData(waitingList)
end

function s_CSM_UIC_ChatEntry:OnActive()
end

function s_CSM_UIC_ChatEntry:OnClear(waitingList)
end

function s_CSM_UIC_ChatEntry:OnUnInitialize()
end

return s_CSM_UIC_ChatEntry
