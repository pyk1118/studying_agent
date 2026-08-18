"""
多智能体框架 - 智能体模块
"""
from agent.base import BaseAgent
from agent.profile_agent import ProfileAgent
from agent.document_agent import DocumentAgent
from agent.mindmap_agent import MindmapAgent
from agent.quiz_agent import QuizAgent
from agent.code_agent import CodeAgent
from agent.tutor_agent import TutorAgent
from agent.orchestrator import OrchestratorAgent

__all__ = [
    "BaseAgent",
    "ProfileAgent",
    "DocumentAgent",
    "MindmapAgent",
    "QuizAgent",
    "CodeAgent",
    "TutorAgent",
    "OrchestratorAgent",
]
