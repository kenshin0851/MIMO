function symbols = symbolize_bits(bits, M)
    % symbolize_bits: 비트를 M-QAM 심볼로 변환하는 함수
    % bits: [Nt x log2(M)] 형태의 비트 행렬
    % M: 변조 차수 (4: QPSK, 16: 16QAM, 64: 64QAM)
    % Nt: 송신 안테나 수
    
    if M == 4  % QPSK
        % 00 -> 1+j, 01 -> -1+j, 11 -> -1-j, 10 -> 1-j
        % 1/sqrt(2):크기를 1로 만들기 위해서
        real_part = 1 - 2*bits(:, 2);
        imag_part = 1 - 2*bits(:, 1);
        symbols = (1/sqrt(2)) * (real_part + 1j*imag_part);
        
%%AI를 사용하여 만들어봄
    elseif M == 16 % 16-QAM (Gray Coding 수동 구현)
        % bits(:, 1:2)는 Imaginary part, bits(:, 3:4)는 Real part로 할당
        
        % Real Part (I) 매핑
        b3 = bits(:, 3); b4 = bits(:, 4);
        real_val = (2*b3 - 1) .* (3 - 2*b4);
        
        % Imaginary Part (Q) 매핑
        b1 = bits(:, 1); b2 = bits(:, 2);
        imag_val = (2*b1 - 1) .* (3 - 2*b2);
        
        % 16-QAM 정규화 계수: 1/sqrt(10)
        symbols = (1/sqrt(10)) * (real_val + 1j*imag_val);
        
    else
        error('지원하지 않는 변조 방식입니다. (4 또는 16만 가능)');
    end
end