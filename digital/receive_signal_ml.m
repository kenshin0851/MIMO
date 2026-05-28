function rx_bits = receive_signal_ml(y, H, M, Nt)
    % y: 수신 신호, H: 채널, M: 변조 차수, Nt: 송신 안테나 수
    
    k = log2(M);
    
    all_possible_bits = dec2bin(0:M^Nt-1, Nt*k) - '0';
    num_comb = size(all_possible_bits, 1);
    
    min_dist = inf;
    best_bits = zeros(Nt, k);
    
    % 2. 모든 조합에 대해 전수 조사
    for i = 1:num_comb
        % 각 조합의 비트를 가져와서 심볼화
        current_bits_raw = all_possible_bits(i, :);
        current_bits = reshape(current_bits_raw, k, Nt)';
        
        % 기존에 만든 symbolize_bits 함수 활용 (M=4 또는 16)
        current_x = symbolize_bits(current_bits, M);
        
        % 유클리드 거리 계산: ||y - Hx||^2
        dist = norm(y - H * current_x)^2;
        
        % 가장 작은 거리를 가진 조합 저장
        if dist < min_dist
            min_dist = dist;
            best_bits = current_bits;
        end
    end
    
    rx_bits = best_bits;
end