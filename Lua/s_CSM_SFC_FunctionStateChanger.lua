local s_CSM_SFC_FunctionStateChanger = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SFC_FunctionStateChanger:OnConstruct()
  self.SystemFunctionInfoCenter = self:GetSubModuleOtherSystem("SystemFunctionInfoCenter")
  self.NeedTickFunctionInfoList = {}
end

function s_CSM_SFC_FunctionStateChanger:OnInitialize()
end

function s_CSM_SFC_FunctionStateChanger:MarkFunctionStateChanged(FunctionInfo)
  for _, ExistingFunctionInfo in ipairs(self.NeedTickFunctionInfoList) do
    if ExistingFunctionInfo == FunctionInfo then
      return
    end
  end
  self.NeedTickFunctionInfoList[#self.NeedTickFunctionInfoList + 1] = FunctionInfo
end

function s_CSM_SFC_FunctionStateChanger:UnMarkFunctionStateChanged(FunctionInfo)
  for Index, ExistingFunctionInfo in ipairs(self.NeedTickFunctionInfoList) do
    if ExistingFunctionInfo == FunctionInfo then
      table.remove(self.NeedTickFunctionInfoList, Index)
      return
    end
  end
end

function s_CSM_SFC_FunctionStateChanger:OnCoreTick(DeltaTime)
  self:ApplyAllFunctionStateChange()
end

function s_CSM_SFC_FunctionStateChanger:ApplyAllFunctionStateChange()
  if #self.NeedTickFunctionInfoList < 1 then
    return
  end
  local NeedTickFunctionInfoList = _SP.CopyTable(self.NeedTickFunctionInfoList, self.SystemFunctionInfoCenter:BorrowTempTable())
  for FunctionType, FunctionInfo in ipairs(NeedTickFunctionInfoList) do
    if FunctionInfo:GetIsMarkAsChanged() == true then
      FunctionInfo:ApplyStateChange()
    end
  end
  self.SystemFunctionInfoCenter:ReturnTempTable(NeedTickFunctionInfoList)
end

return s_CSM_SFC_FunctionStateChanger
