local lt_Common_TaskAccept = {}
local SubModuleConfig = require("Module/CommonSubModule/SubModule_TaskAcceptSystem/SMC_Common_TaskAcceptSystem")

function lt_Common_TaskAccept:OnConstruct(parentSystem, tableData, finishedConditions)
  self.ParentSystem = parentSystem
  self.TaskID = tableData.TaskID
  self.TaskType = tableData.TaskType
end

return lt_Common_TaskAccept
