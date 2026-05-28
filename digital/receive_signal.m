function rx_bits = receive_signal(y, H, M, Nt)
    % receive_signal: ZF 검출 및 복조 함수
    % y: 수신 신호 벡터 [Nr x 1]
    % H: 채널 행렬 [Nr x Nt]
    % M: 변조 차수
    % Nt: 송신 안테나 수

    % 신호 추정
    W_zf = inv(H'*H)*H';
    x_hat = W_zf * y;

    % 추정된 신호를 비트로 바꿈
    k = log2(M);
    rx_bits = zeros(Nt, k);

    if M == 4 % QPSK
        %조건문을 이용한 방식
        % Real part
        rx_bits(:, 2) = real(x_hat) < 0;
        % Imaginary part
        rx_bits(:, 1) = imag(x_hat) < 0;
        
%%AI 사용하여 만들어봄
    elseif M == 16 % 16-QAM 수동 복조
        % 송신 시 곱했던 1/sqrt(10)을 역으로 곱해 격자 좌표(-3, -1, 1, 3)로 복원
        x_hat_scaled = x_hat * sqrt(10);
        
        % Real Part (I)에서 bits 3 & 4 추출
        re = real(x_hat_scaled);
        rx_bits(:, 3) = re > 0;          % 첫 번째 비트(b3): 양수면 1, 음수면 0
        rx_bits(:, 4) = abs(re) < 2;     % 두 번째 비트(b4): 절대값이 2보다 작으면 1, 크면 0
        
        % Imaginary Part (Q)에서 bits 1 & 2 추출
        im = imag(x_hat_scaled);
        rx_bits(:, 1) = im > 0;          % 첫 번째 비트(b1): 양수면 1, 음수면 0
        rx_bits(:, 2) = abs(im) < 2;     % 두 번째 비트(b2): 절대값이 2보다 작으면 1, 크면 0
        % 주의: 위 logic은 symbolize_bits에서 구현한 Gray Mapping의 정확한 역방향입니다.
        
    else
        error('지원하지 않는 변조 방식입니다.');
    end
end