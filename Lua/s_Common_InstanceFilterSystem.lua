local TemplateFilterImpl_FunctionalNPCByTask = require("Module/CommonSubModule/SubModule_InstanceSystem/ModuleSystem/Filter/lt_Common_FilterImpl_FunctionalNPCByTask")
local s_Common_InstanceFilterSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_InstanceFilterSystem:OnConstruct()
  self.Impls = {}
  self.GlobalRefMap = {}
  self.OnExpectedFilterChanged = _SP.DeclarationUtil.LuaDelegate()
  local Impl_FunctionalNPCByTask = TemplateFilterImpl_FunctionalNPCByTask.New(self)
  table.insert(self.Impls, Impl_FunctionalNPCByTask)
  for i = 1, #self.Impls do
    local ImplItem = self.Impls[i]
    ImplItem.OnExpectedFilterChanged:Bind(self, self.OnImplExpectedChanged)
  end
end

function s_Common_InstanceFilterSystem:OnInitialize(WaitingList)
  for i = 1, #self.Impls do
    self.Impls[i]:OnInit()
  end
end

function s_Common_InstanceFilterSystem:OnUnInitialize()
  for i = 1, #self.Impls do
    local ImplItem = self.Impls[i]
    if nil ~= ImplItem then
      ImplItem:OnUninit()
      if nil ~= ImplItem.OnExpectedFilterChanged then
        ImplItem.OnExpectedFilterChanged:UnBind()
      end
    end
  end
  self.Impls = {}
  self.GlobalRefMap = {}
end

function s_Common_InstanceFilterSystem:IsFilter(sysIdx, iid)
  local SubGlobal = self.GlobalRefMap[sysIdx]
  return nil ~= SubGlobal and nil ~= SubGlobal[iid]
end

function s_Common_InstanceFilterSystem:OnImplExpectedChanged(SelfAddedBySys, SelfRemovedBySys)
  local RealAddedBySys = {}
  local RealRemovedBySys = {}
  if nil ~= SelfAddedBySys then
    for SysIdx, IIDs in pairs(SelfAddedBySys) do
      local SubGlobal = self.GlobalRefMap[SysIdx]
      if nil == SubGlobal then
        SubGlobal = {}
        self.GlobalRefMap[SysIdx] = SubGlobal
      end
      for i = 1, #IIDs do
        local IID = IIDs[i]
        local Prev = SubGlobal[IID] or 0
        SubGlobal[IID] = Prev + 1
        if 0 == Prev then
          local Bucket = RealAddedBySys[SysIdx]
          if nil == Bucket then
            Bucket = {}
            RealAddedBySys[SysIdx] = Bucket
          end
          table.insert(Bucket, IID)
        end
      end
    end
  end
  if nil ~= SelfRemovedBySys then
    for SysIdx, IIDs in pairs(SelfRemovedBySys) do
      local SubGlobal = self.GlobalRefMap[SysIdx]
      if nil ~= SubGlobal then
        for i = 1, #IIDs do
          local IID = IIDs[i]
          local Cnt = SubGlobal[IID]
          if nil ~= Cnt then
            if Cnt <= 1 then
              SubGlobal[IID] = nil
              local Bucket = RealRemovedBySys[SysIdx]
              if nil == Bucket then
                Bucket = {}
                RealRemovedBySys[SysIdx] = Bucket
              end
              table.insert(Bucket, IID)
            else
              SubGlobal[IID] = Cnt - 1
            end
          end
        end
      end
    end
  end
  if nil == next(RealAddedBySys) and nil == next(RealRemovedBySys) then
    return
  end
  self.OnExpectedFilterChanged:ExecuteIfBind(RealAddedBySys, RealRemovedBySys)
end

return s_Common_InstanceFilterSystem
