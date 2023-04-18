using NLog;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Helper
{
    public class ExceptionLog
    {
		private static Logger logger = LogManager.GetLogger("Info");
		private static Logger loggerEx = LogManager.GetLogger("Exception");
		private static Logger loggerWr = LogManager.GetLogger("Warning");
		private static Logger loggerException = LogManager.GetLogger("Exception");
		public static void WriteDebbugLog(string msg, string className, string methodName)
		{
			try
			{
				loggerEx.Warn(msg + Environment.NewLine + "ClassName: " + className + Environment.NewLine + "MethodName: " + methodName);
			}
			catch (Exception e)
			{
				loggerEx.Error(e);
			}
		}
		public static void WriteInfoLog(string msg, string className, string methodName)
		{
			try
			{
				logger.Info(msg + Environment.NewLine + "ClassName: " + className + Environment.NewLine + "MethodName: " + methodName);
			}
			catch (Exception e)
			{
				loggerEx.Error(e);
			}
		}

		public static void WriteWarninglog(string msg, string className, string methodName)
		{
			try
			{
				loggerWr.Warn(msg + Environment.NewLine + "ClassName: " + className + Environment.NewLine + "MethodName: " + methodName);
			}
			catch (Exception e)
			{
				loggerEx.Error(e);
			}
		}
		public static void WriteErrorLog(Exception exp)
		{
			try
			{
				loggerException.Error(exp);
			}
			catch (Exception e)
			{
				loggerException.Error(e);
			}
		}
	}
}
