from pydantic import BaseModel, EmailStr
from typing import List, Optional
from datetime import datetime
from .models import UserRole, MedicalStatus

class Token(BaseModel):
    access_token: str
    token_type: str

class TokenData(BaseModel):
    email: Optional[str] = None
    role: Optional[str] = None

class UserBase(BaseModel):
    email: EmailStr
    name: str
    role: UserRole
    group_id: Optional[int] = None

class UserCreate(UserBase):
    password: str

class User(UserBase):
    id: int
    created_at: datetime

    class Config:
        from_attributes = True

class GroupBase(BaseModel):
    name: str

class Group(GroupBase):
    id: int

    class Config:
        from_attributes = True

class ScheduleItemBase(BaseModel):
    group_id: int
    subject: str
    teacher_id: int
    room: str
    weekday: int
    start_time: str
    end_time: str

class ScheduleItem(ScheduleItemBase):
    id: int

    class Config:
        from_attributes = True

class QuestionBase(BaseModel):
    text: str
    options: List[str]
    correct_index: int

class Question(QuestionBase):
    id: int
    test_id: int

    class Config:
        from_attributes = True

class TestBase(BaseModel):
    title: str
    subject: str
    teacher_id: int

class TestCreate(TestBase):
    questions: List[QuestionBase]

class Test(TestBase):
    id: int
    created_at: datetime
    questions: List[Question]

    class Config:
        from_attributes = True

class TestResultBase(BaseModel):
    test_id: int
    score: int
    total_questions: int

class TestResult(TestResultBase):
    id: int
    user_id: int
    created_at: datetime

    class Config:
        from_attributes = True

class MoodLogBase(BaseModel):
    level: int
    note: Optional[str] = None

class MoodLog(MoodLogBase):
    id: int
    user_id: int
    date: datetime

    class Config:
        from_attributes = True

class MedicalDocumentBase(BaseModel):
    type: str
    start_date: datetime
    end_date: datetime
    reason: str
    comment: Optional[str] = None

class MedicalDocumentUpdate(BaseModel):
    status: MedicalStatus
    comment: Optional[str] = None

class MedicalDocument(MedicalDocumentBase):
    id: int
    user_id: int
    status: MedicalStatus
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True
