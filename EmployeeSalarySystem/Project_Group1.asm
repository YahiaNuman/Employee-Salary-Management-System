;====================================================================
; Project: Employee Salary Management System (ESMS)
; Course: Microcomputer Systems and Assembly Language 1301224
; Instructor: Dr. Mohammed Khader / Dr. Khaled Alhashash
; Group Members:
;   [Name 1] - [ID 1]
;   [Name 2] - [ID 2]
;   [Name 3] - [ID 3]
; Phase: 3 - Implementation
; Due Date: [Date]
; Description: Complete salary management system with employee
;              data entry, net salary calculation, department
;              statistics, overall statistics, and salary histogram.
; CLOs: S1 (I/O operations), S2 (arithmetic/string/memory),
;       C1 (register usage)
;====================================================================

TITLE Employee Salary Management System (Project_GroupX.asm)

INCLUDE Irvine32.inc

.data

lineEq BYTE "================================================",0
lineDash BYTE "----------------------------------------",0
titleHead BYTE " EMPLOYEE SALARY MANAGEMENT SYSTEM",0

menu1 BYTE "1. Add New Employee",0
menu2 BYTE "2. Display Pay Slip",0
menu3 BYTE "3. Department Statistics",0
menu4 BYTE "4. Exit Program",0
msgChoice BYTE "Enter your choice (1-4): ",0

MAX_EMP_CONST = 50
NAME_SIZE_CONST = 21

employeeCount DWORD 0

; Arrays for employee records
employeeNames BYTE MAX_EMP_CONST * NAME_SIZE_CONST DUP(0)
employeeIDs DWORD MAX_EMP_CONST DUP(0)
departments BYTE MAX_EMP_CONST DUP(0)
basicSalaries DWORD MAX_EMP_CONST DUP(0)
allowancesArr DWORD MAX_EMP_CONST DUP(0)
deductionsArr DWORD MAX_EMP_CONST DUP(0)
netSalaries DWORD MAX_EMP_CONST DUP(0)

; Department statistics arrays
deptCount DWORD 5 DUP(0)
deptTotal DWORD 5 DUP(0)
deptMin DWORD 5 DUP(0)
deptMax DWORD 5 DUP(0)

; Salary bracket distribution
bracketCount DWORD 5 DUP(0)

; Overall statistics
overallTotal DWORD 0
overallMin DWORD 0
overallMax DWORD 0
overallAvg DWORD 0

tempName BYTE 32 DUP(0)
nameLen DWORD ?

msgName BYTE "Enter employee name: ",0
msgID BYTE "Enter employee ID (6 digits): ",0
msgDept BYTE "Enter department code (1-5): ",0
msgBasic BYTE "Enter basic salary (500-20000 JOD): ",0
msgAllow BYTE "Enter allowances (0-5000 JOD): ",0
msgDed BYTE "Enter deductions (0-3000 JOD): ",0
msgAdded BYTE "Employee added successfully!",0

msgInvalid BYTE "Invalid input, try again.",0
msgFull BYTE "ERROR: Maximum employees reached!",0
msgNotFound BYTE "ERROR: Employee ID not found!",0
msgSearchID BYTE "Enter employee ID to display: ",0

payHdr BYTE " PAY SLIP",0
statHdr BYTE " DEPARTMENT STATISTICS",0
overallHdr BYTE " OVERALL STATISTICS",0
histHdr BYTE " SALARY DISTRIBUTION HISTOGRAM",0

lblName BYTE "Employee Name: ",0
lblID BYTE "Employee ID: ",0
lblDept BYTE "Department: ",0
lblBasic BYTE "Basic Salary: ",0
lblAllow BYTE "Allowances: ",0
lblDed BYTE "Deductions: ",0
lblNet BYTE "Net Salary: ",0
lblJOD BYTE " JOD",0

lblAvg BYTE "Average Salary: ",0
lblLow BYTE "Lowest Salary: ",0
lblHigh BYTE "Highest Salary: ",0
lblEmployees BYTE " employees",0
lblDepartment BYTE "Department ",0
lblNA BYTE "N/A",0
lblTotalEmployees BYTE "Total Employees: ",0
lblTotalSalary BYTE "Total Net Salary: ",0

hist0 BYTE "0-499     : ",0
hist1 BYTE "500-999   : ",0
hist2 BYTE "1000-1499 : ",0
hist3 BYTE "1500-1999 : ",0
hist4 BYTE "2000+     : ",0

.code

main PROC
    ; Initialize arrays and counters
    call Initialize

MenuLoop:
    call DisplayMenu
    call ReadDec

    cmp eax, 1
    je AddOpt
    cmp eax, 2
    je PayOpt
    cmp eax, 3
    je StatOpt
    cmp eax, 4
    je ExitOpt

    mov edx, OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp MenuLoop

AddOpt:
    call AddEmployee
    jmp MenuLoop

PayOpt:
    call DisplayPaySlip
    jmp MenuLoop

StatOpt:
    call DisplayDepartmentStats
    call DisplayOverallStats
    call DisplayHistogram
    jmp MenuLoop

ExitOpt:
    exit
main ENDP

; Initialize counters and statistics arrays
Initialize PROC
    mov ecx, 5
    mov esi, 0

InitLoop:
    mov deptCount[esi], 0
    mov deptTotal[esi], 0
    mov deptMin[esi], 0
    mov deptMax[esi], 0
    mov bracketCount[esi], 0
    add esi, 4
    loop InitLoop

    mov employeeCount, 0
    mov overallTotal, 0
    mov overallMin, 0
    mov overallMax, 0
    mov overallAvg, 0
    ret
Initialize ENDP

; Display main menu
DisplayMenu PROC
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf
    mov edx, OFFSET titleHead
    call WriteString
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf

    mov edx, OFFSET menu1
    call WriteString
    call Crlf
    mov edx, OFFSET menu2
    call WriteString
    call Crlf
    mov edx, OFFSET menu3
    call WriteString
    call Crlf
    mov edx, OFFSET menu4
    call WriteString
    call Crlf

    mov edx, OFFSET msgChoice
    call WriteString
    ret
DisplayMenu ENDP

; Add new employee with validation
AddEmployee PROC
    mov eax, employeeCount
    cmp eax, MAX_EMP_CONST
    jae FullEmployees

    mov edi, employeeCount

ReadNameAgain:
    mov edx, OFFSET msgName
    call WriteString
    mov edx, OFFSET tempName
    mov ecx, 31
    call ReadString
    mov nameLen, eax

    cmp eax, 1
    jb BadName
    cmp eax, 20
    ja BadName

    push edi
    call StoreEmployeeName
    pop edi
    jmp NameOK

BadName:
    mov edx, OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp ReadNameAgain

NameOK:
ReadIDAgain:
    mov edx, OFFSET msgID
    call WriteString
    call ReadDec
    call ValidateID
    cmp ebx, 1
    jne BadID

    push eax
    call CheckDuplicateID
    cmp ebx, 1
    pop eax
    je BadID

    mov esi, edi
    shl esi, 2
    mov employeeIDs[esi], eax
    jmp ID_OK

BadID:
    mov edx, OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp ReadIDAgain

ID_OK:
ReadDeptAgain:
    mov edx, OFFSET msgDept
    call WriteString
    call ReadDec
    call ValidateDepartment
    cmp ebx, 1
    jne BadDept

    mov departments[edi], al
    jmp DeptOK

BadDept:
    mov edx, OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp ReadDeptAgain

DeptOK:
ReadBasicAgain:
    mov edx, OFFSET msgBasic
    call WriteString
    call ReadDec
    mov ebx, 500
    mov ecx, 20000
    call ValidateRange
    cmp edx, 1
    jne BadBasic

    mov esi, edi
    shl esi, 2
    mov basicSalaries[esi], eax
    jmp BasicOK

BadBasic:
    mov edx, OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp ReadBasicAgain

BasicOK:
ReadAllowAgain:
    mov edx, OFFSET msgAllow
    call WriteString
    call ReadDec
    mov ebx, 0
    mov ecx, 5000
    call ValidateRange
    cmp edx, 1
    jne BadAllow

    mov esi, edi
    shl esi, 2
    mov allowancesArr[esi], eax
    jmp AllowOK

BadAllow:
    mov edx, OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp ReadAllowAgain

AllowOK:
ReadDedAgain:
    mov edx, OFFSET msgDed
    call WriteString
    call ReadDec
    mov ebx, 0
    mov ecx, 3000
    call ValidateRange
    cmp edx, 1
    jne BadDed

    mov esi, edi
    shl esi, 2
    mov deductionsArr[esi], eax
    jmp DedOK

BadDed:
    mov edx, OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp ReadDedAgain

DedOK:
    push edi
    call CalcNetSalary
    pop edi

    push edi
    call UpdateStatistics
    pop edi

    inc employeeCount

    mov edx, OFFSET msgAdded
    call WriteString
    call Crlf
    ret

FullEmployees:
    mov edx, OFFSET msgFull
    call WriteString
    call Crlf
    ret
AddEmployee ENDP

; Store employee name in employeeNames array
StoreEmployeeName PROC
    mov eax, edi
    mov ebx, NAME_SIZE_CONST
    mul ebx

    lea edi, employeeNames
    add edi, eax
    lea esi, tempName

    mov ecx, NAME_SIZE_CONST

ClearName:
    mov BYTE PTR [edi], 0
    inc edi
    loop ClearName

    mov eax, employeeCount
    mov ebx, NAME_SIZE_CONST
    mul ebx

    lea edi, employeeNames
    add edi, eax
    lea esi, tempName

    mov ecx, nameLen
    rep movsb
    mov BYTE PTR [edi], 0
    ret
StoreEmployeeName ENDP

; Validate employee ID: 100000 - 999999
ValidateID PROC
    mov ebx, 0
    cmp eax, 100000
    jb BadIDFormat
    cmp eax, 999999
    ja BadIDFormat
    mov ebx, 1

BadIDFormat:
    ret
ValidateID ENDP

; Check if employee ID already exists
CheckDuplicateID PROC
    mov ebx, 0
    mov ecx, employeeCount
    mov esi, 0

CheckLoop:
    cmp ecx, 0
    je CheckDone

    cmp employeeIDs[esi], eax
    je FoundDuplicate

    add esi, 4
    dec ecx
    jmp CheckLoop

FoundDuplicate:
    mov ebx, 1

CheckDone:
    ret
CheckDuplicateID ENDP

; Validate department code: 1 - 5
ValidateDepartment PROC
    mov ebx, 0
    cmp eax, 1
    jb BadDepartment
    cmp eax, 5
    ja BadDepartment
    mov ebx, 1

BadDepartment:
    ret
ValidateDepartment ENDP

; Validate input range
ValidateRange PROC
    mov edx, 0
    cmp eax, ebx
    jb RangeBad
    cmp eax, ecx
    ja RangeBad
    mov edx, 1

RangeBad:
    ret
ValidateRange ENDP

; Calculate net salary = basic + allowances - deductions
CalcNetSalary PROC
    mov eax, edi
    shl eax, 2
    mov esi, eax

    mov eax, basicSalaries[esi]
    add eax, allowancesArr[esi]
    sub eax, deductionsArr[esi]

    mov netSalaries[esi], eax
    ret
CalcNetSalary ENDP

; Update department statistics and salary brackets
UpdateStatistics PROC
    movzx eax, departments[edi]
    dec eax
    shl eax, 2
    mov ebx, eax

    mov esi, edi
    shl esi, 2

    mov eax, netSalaries[esi]

    add deptTotal[ebx], eax
    inc deptCount[ebx]

    cmp deptCount[ebx], 1
    jne NotFirstDept

    mov deptMin[ebx], eax
    mov deptMax[ebx], eax
    jmp DeptUpdated

NotFirstDept:
    cmp eax, deptMin[ebx]
    jae SkipDeptMin
    mov deptMin[ebx], eax

SkipDeptMin:
    cmp eax, deptMax[ebx]
    jbe DeptUpdated
    mov deptMax[ebx], eax

DeptUpdated:
    call UpdateHistogram
    ret
UpdateStatistics ENDP

; Update salary distribution bracket
UpdateHistogram PROC
    cmp eax, 500
    jb B0
    cmp eax, 1000
    jb B1
    cmp eax, 1500
    jb B2
    cmp eax, 2000
    jb B3
    jmp B4

B0:
    inc bracketCount[0]
    ret

B1:
    inc bracketCount[4]
    ret

B2:
    inc bracketCount[8]
    ret

B3:
    inc bracketCount[12]
    ret

B4:
    inc bracketCount[16]
    ret
UpdateHistogram ENDP

; Search for employee by ID
FindEmployeeByID PROC
    mov ecx, employeeCount
    mov esi, 0
    mov edi, 0
    mov ebx, 0

FindLoop:
    cmp ecx, 0
    je FindDone

    cmp employeeIDs[esi], eax
    je FoundEmployee

    add esi, 4
    inc edi
    dec ecx
    jmp FindLoop

FoundEmployee:
    mov ebx, 1

FindDone:
    ret
FindEmployeeByID ENDP

; Display individual pay slip
DisplayPaySlip PROC
    mov edx, OFFSET msgSearchID
    call WriteString
    call ReadDec

    call FindEmployeeByID
    cmp ebx, 1
    jne PayNotFound

    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf
    mov edx, OFFSET payHdr
    call WriteString
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf
    mov edx, OFFSET lineDash
    call WriteString
    call Crlf

    mov edx, OFFSET lblName
    call WriteString
    mov eax, edi
    mov ebx, NAME_SIZE_CONST
    mul ebx
    lea edx, employeeNames
    add edx, eax
    call WriteString
    call Crlf

    mov esi, edi
    shl esi, 2

    mov edx, OFFSET lblID
    call WriteString
    mov eax, employeeIDs[esi]
    call WriteDec
    call Crlf

    mov edx, OFFSET lblDept
    call WriteString
    movzx eax, departments[edi]
    call WriteDec
    call Crlf

    mov edx, OFFSET lblBasic
    call WriteString
    mov eax, basicSalaries[esi]
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lblAllow
    call WriteString
    mov eax, allowancesArr[esi]
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lblDed
    call WriteString
    mov eax, deductionsArr[esi]
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lineDash
    call WriteString
    call Crlf

    mov edx, OFFSET lblNet
    call WriteString
    mov eax, netSalaries[esi]
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lineDash
    call WriteString
    call Crlf
    ret

PayNotFound:
    mov edx, OFFSET msgNotFound
    call WriteString
    call Crlf
    ret
DisplayPaySlip ENDP

; Display statistics for all departments
DisplayDepartmentStats PROC
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf
    mov edx, OFFSET statHdr
    call WriteString
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf

    mov ecx, 5
    mov esi, 0
    mov edi, 1

DeptLoop:
    mov edx, OFFSET lblDepartment
    call WriteString
    mov eax, edi
    call WriteDec
    mov al, ':'
    call WriteChar
    mov al, ' '
    call WriteChar

    mov eax, deptCount[esi]
    call WriteDec
    mov edx, OFFSET lblEmployees
    call WriteString
    call Crlf

    cmp deptCount[esi], 0
    je EmptyDept

    mov edx, OFFSET lblAvg
    call WriteString
    mov eax, deptTotal[esi]
    mov edx, 0
    mov ebx, deptCount[esi]
    div ebx
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lblLow
    call WriteString
    mov eax, deptMin[esi]
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lblHigh
    call WriteString
    mov eax, deptMax[esi]
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf
    jmp NextDept

EmptyDept:
    mov edx, OFFSET lblAvg
    call WriteString
    mov edx, OFFSET lblNA
    call WriteString
    call Crlf

    mov edx, OFFSET lblLow
    call WriteString
    mov edx, OFFSET lblNA
    call WriteString
    call Crlf

    mov edx, OFFSET lblHigh
    call WriteString
    mov edx, OFFSET lblNA
    call WriteString
    call Crlf

NextDept:
    call Crlf
    add esi, 4
    inc edi
    dec ecx
    jnz DeptLoop

    ret
DisplayDepartmentStats ENDP

; Display overall statistics across all departments
DisplayOverallStats PROC
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf
    mov edx, OFFSET overallHdr
    call WriteString
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf

    mov edx, OFFSET lblTotalEmployees
    call WriteString
    mov eax, employeeCount
    call WriteDec
    call Crlf

    cmp employeeCount, 0
    je NoOverallData

    mov overallTotal, 0

    mov eax, netSalaries[0]
    mov overallMin, eax
    mov overallMax, eax

    mov ecx, employeeCount
    mov esi, 0

OverallLoop:
    mov eax, netSalaries[esi]
    add overallTotal, eax

    cmp eax, overallMin
    jae SkipOverallMin
    mov overallMin, eax

SkipOverallMin:
    cmp eax, overallMax
    jbe SkipOverallMax
    mov overallMax, eax

SkipOverallMax:
    add esi, 4
    dec ecx
    jnz OverallLoop

    mov eax, overallTotal
    mov edx, 0
    mov ebx, employeeCount
    div ebx
    mov overallAvg, eax

    mov edx, OFFSET lblAvg
    call WriteString
    mov eax, overallAvg
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lblLow
    call WriteString
    mov eax, overallMin
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf

    mov edx, OFFSET lblHigh
    call WriteString
    mov eax, overallMax
    call WriteDec
    mov edx, OFFSET lblJOD
    call WriteString
    call Crlf
    ret

NoOverallData:
    mov edx, OFFSET lblAvg
    call WriteString
    mov edx, OFFSET lblNA
    call WriteString
    call Crlf

    mov edx, OFFSET lblLow
    call WriteString
    mov edx, OFFSET lblNA
    call WriteString
    call Crlf

    mov edx, OFFSET lblHigh
    call WriteString
    mov edx, OFFSET lblNA
    call WriteString
    call Crlf
    ret
DisplayOverallStats ENDP

; Display salary distribution histogram
DisplayHistogram PROC
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf
    mov edx, OFFSET histHdr
    call WriteString
    call Crlf
    mov edx, OFFSET lineEq
    call WriteString
    call Crlf

    mov edx, OFFSET hist0
    call WriteString
    mov eax, bracketCount[0]
    call PrintStars
    call Crlf

    mov edx, OFFSET hist1
    call WriteString
    mov eax, bracketCount[4]
    call PrintStars
    call Crlf

    mov edx, OFFSET hist2
    call WriteString
    mov eax, bracketCount[8]
    call PrintStars
    call Crlf

    mov edx, OFFSET hist3
    call WriteString
    mov eax, bracketCount[12]
    call PrintStars
    call Crlf

    mov edx, OFFSET hist4
    call WriteString
    mov eax, bracketCount[16]
    call PrintStars
    call Crlf

    mov edx, OFFSET lineEq
    call WriteString
    call Crlf
    ret
DisplayHistogram ENDP

; Print stars according to bracket count
PrintStars PROC
    mov ebx, eax

StarLoop:
    cmp ebx, 0
    je StarDone
    mov al, '*'
    call WriteChar
    dec ebx
    jmp StarLoop

StarDone:
    ret
PrintStars ENDP

END main