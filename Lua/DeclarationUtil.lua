local DeclarationUtil = {}
DeclarationUtil._LuaDelegate = require(_SP.CommonDefine.LuaFilePath.LuaDelegate)
DeclarationUtil._LuaMultiCastDelegate = require(_SP.CommonDefine.LuaFilePath.LuaMultiCastDelegate)
DeclarationUtil._WaitingList = require(_SP.CommonDefine.LuaFilePath.WaitingList)
DeclarationUtil._LuaTimerEvent = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent)
DeclarationUtil._EventDispatcher = require(_SP.CommonDefine.LuaFilePath.LuaEventDispatcher)
DeclarationUtil._LuaArray = require(_SP.CommonDefine.LuaFilePath.LuaArray)
DeclarationUtil._LuaTuple = require(_SP.CommonDefine.LuaFilePath.LuaTuple)
DeclarationUtil._CheckerAgent = require(_SP.CommonDefine.LuaFilePath.CheckerAgent)
DeclarationUtil._LuaDoublyLinkedList = require(_SP.CommonDefine.LuaFilePath.LuaDoublyLinkedList)

function DeclarationUtil.LuaDelegate(...)
  return _SP.DeclarationUtil._LuaDelegate.New(...)
end

function DeclarationUtil.LuaMultiCastDelegate(...)
  return _SP.DeclarationUtil._LuaMultiCastDelegate.New(...)
end

function DeclarationUtil.WaitingList(...)
  return _SP.DeclarationUtil._WaitingList.New(...)
end

function DeclarationUtil.LuaTimerEvent(...)
  return _SP.DeclarationUtil._LuaTimerEvent.New(...)
end

function DeclarationUtil.EventDispatcher(...)
  return _SP.DeclarationUtil._EventDispatcher.New(...)
end

function DeclarationUtil.SubModuleController(SubModuleControllerPath, ...)
  return _SP.LuaClass_CustomConstruct(require(SubModuleControllerPath), nil)
end

function DeclarationUtil.LuaArray(...)
  return _SP.DeclarationUtil._LuaArray.new(...)
end

function DeclarationUtil.LuaTuple(...)
  return _SP.DeclarationUtil._LuaTuple.new(...)
end

function DeclarationUtil.CheckerAgent(...)
  return _SP.DeclarationUtil._CheckerAgent.New(...)
end

function DeclarationUtil.LuaDoublyLinkedList(...)
  return _SP.DeclarationUtil._LuaDoublyLinkedList.new(...)
end

return DeclarationUtil
