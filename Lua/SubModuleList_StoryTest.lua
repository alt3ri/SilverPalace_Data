local SubModuleList_StoryTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleSubModuleList)
local SubModuleList_Story = require("Module/MainModule_Story/SubModuleList_Story")
local SupperSubModuleList = {
  table.unpack(SubModuleList_Story.value)
}
SubModuleList_StoryTest.value = {
  {
    SubModuleName = "StoryTest",
    SubModulePath = "/Module/MainModule_StoryTest/SM_ST_StoryTest/SM_ST_StoryTest"
  },
  {
    SubModuleName = "StoryEntrance",
    SubModulePath = "Module/CommonSubModule/SubModule_StoryEntrance/SM_Common_StoryEntrance"
  }
}
SubModuleList_StoryTest.value = table.move(SubModuleList_StoryTest.value, 1, #SubModuleList_StoryTest.value, #SupperSubModuleList + 1, SupperSubModuleList)
return SubModuleList_StoryTest
