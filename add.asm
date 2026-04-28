.data
X1: .word 1,-4,8,-9,5,6,-10,19,22,23  # 测试数组1
X2: .word 121,-124,138,-199,255,2566,-1034,1019,2032,2033  # 测试数组2
msg_odd: .asciiz " odd_sum = "	#.asciiz是自动在字符串后面加'\0'，即空结束符，Mars不能用中文输出，会输出不出来
msg_even: .asciiz "\n even_sum = "

.text
.globl main	#把main声明为全局可见，让链接器/模拟器知道这是程序的入口，相当于c语言的int main()

#j main	#跳转到main，否则会一直在peno死循环
# -------------------------
# 主程序
# -------------------------
main:
    # 调用数组 X1
    la $a0, X1        # X1或X2地址
    li $a1, 10        # 数组长度
    jal PENO          # 调用子程序
    # 保存结果到临时寄存器，避免被系统调用修改
    move $t3, $v0	# $t3 = 正奇数和
    move $t4, $v1	# $t4 = 负偶数和
    # 输出结果
    li $v0, 4	# 系统调用号4：打印字符串
    la $a0, msg_odd	# 加载 msg_odd 的地址到 $a0
    syscall	# 调用操作系统打印字符串，此时仅打印 "奇数和 = "，并没有打印实际的奇数和数字。
    li $v0, 1	# 系统调用号1：打印整数
    move $a0, $t3	# 将奇数和放入 $a0
    syscall	# 调用操作系统打印整数

    li $v0, 4
    la $a0, msg_even
    syscall
    li $v0, 1
    move $a0, $t4
    syscall	#system打印$a0放的数据

    # 程序结束
    li $v0, 10
    syscall
# -------------------------
# 子程序 PENO
# -------------------------
# 功能：计算正奇数和和负偶数和
# 输入：$a0 -> X数组地址
#       $a1 -> N 数组长度
# 输出：$v0 -> 正奇数和
#       $v1 -> 负偶数和

PENO:
    move $t0, $a0      # t0 = X数组指针，move作用为把a0复制到t0
    move $t1, $a1      # t1 = 数组长度 N
    li $v0, 0          # 初始化正奇数和,li作用为把v0赋值为0
    li $v1, 0          # 初始化负偶数和

loop:
    beq $t1, $zero, endloop   # 如果N=0，结束循环
    lw $t2, 0($t0)            # 取出当前数组元素
    andi $t3, $t2, 1          # 判断奇偶，奇数最低位为1，addi为位与，add为和
    beq $t3, $zero, even      # 如果最低位为0，偶数
    bgtz $t2,positive	      # 判断是否为正数
    j next
positive:
    add $v0, $v0, $t2         # 正奇数和累加
    j next
even:
    bltz $t2,negative	      #判断是否为负数
    j next
negative:
    add $v1, $v1, $t2         # 负偶数和累加
next:
    addi $t0, $t0, 4          # 移动指针到下一个元素
    addi $t1, $t1, -1         # N减1
    j loop

endloop:
    jr $ra                    # 返回主程序


